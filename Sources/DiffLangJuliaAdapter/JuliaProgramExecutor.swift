import DiffLangSwiftCore
import Foundation
import JuliaCore
import JuliaProcessRuntime

public struct JuliaIRLoweringError: Error, Hashable, Sendable {
    public var message: String
    public var source: SourceLocation

    public init(_ message: String, source: SourceLocation = .unknown) {
        self.message = message
        self.source = source
    }
}

extension JuliaIRLoweringError: LocalizedError {
    public var errorDescription: String? {
        source.line > 0 ? "Line \(source.line): \(message)" : message
    }
}

/// Lowers the portable executable IR into Julia source on macOS.
///
/// This is deliberately an adapter. Julia syntax and capabilities do not leak
/// into DiffLangProgramIR, and unsupported semantic operations fail explicitly.
public struct JuliaProgramLowerer: Sendable {
    public static let capabilities: Set<DiffLangRuntimeCapability> = [
        .scalarArithmetic,
        .functions,
        .controlFlow
    ]

    public init() {}

    public func lower(
        _ program: DiffLangProgramIR,
        entryPoint: String? = nil
    ) throws -> String {
        let entry: DiffLangModuleIR?
        if let entryPoint, !entryPoint.isEmpty {
            entry = program.module(named: entryPoint)
        } else {
            entry = program.modules.first { $0.kind == .program }
        }
        guard let entry else {
            throw JuliaIRLoweringError("The executable IR has no program entry point.")
        }

        var sections = [Self.runtimePrelude]
        for module in program.modules {
            sections.append(try lower(module))
        }
        sections.append("\(try identifier(entry.name, source: entry.source))()")
        return sections.joined(separator: "\n\n") + "\n"
    }

    private func lower(_ module: DiffLangModuleIR) throws -> String {
        let name = try identifier(module.name, source: module.source)
        let parameters = try module.parameters.map {
            try identifier($0, source: module.source)
        }.joined(separator: ", ")
        var bindings = Dictionary(
            uniqueKeysWithValues: module.parameters.map {
                ($0, DiffLangBindingMutability.immutable)
            }
        )
        var statements: [String] = []
        for statement in module.body {
            statements.append(contentsOf: try lower(
                statement,
                indentation: 1,
                bindings: &bindings
            ))
        }
        let body = statements.isEmpty ? ["    nothing"] : statements
        return (["function \(name)(\(parameters))"] + body + ["end"])
            .joined(separator: "\n")
    }

    private func lower(
        _ statement: DiffLangStatementIR,
        indentation: Int,
        bindings: inout [String: DiffLangBindingMutability]
    ) throws -> [String] {
        let prefix = String(repeating: "    ", count: indentation)
        switch statement {
        case .binding(let name, let mutability, let value, let source):
            guard bindings[name] == nil else {
                throw JuliaIRLoweringError(
                    "The name '\(name)' is already declared in this scope.",
                    source: source
                )
            }
            bindings[name] = mutability
            return [
                "\(prefix)local \(try identifier(name, source: source)) = "
                    + "\(try lower(value, source: source))"
            ]

        case .assignment(let target, let operation, let value, let source):
            guard let mutability = bindings[target] else {
                throw JuliaIRLoweringError(
                    "Assignment to '\(target)' requires a prior 'var \(target) = ...' declaration.",
                    source: source
                )
            }
            guard mutability == .mutable else {
                throw JuliaIRLoweringError(
                    "Cannot assign to immutable let binding '\(target)'.",
                    source: source
                )
            }
            return [
                "\(prefix)\(try identifier(target, source: source)) \(operation) "
                    + "\(try lower(value, source: source))"
            ]

        case .output(let values, let source):
            guard !values.isEmpty else { return ["\(prefix)println()"] }
            let rendered = try values.map { try lower($0, source: source) }
                .joined(separator: ", ")
            return [
                "\(prefix)println(join(__difflang_render.([\(rendered)]), \" \"))"
            ]

        case .evaluate(let value, let source):
            return ["\(prefix)\(try lower(value, source: source))"]

        case .conditional(let condition, let thenBody, let elseBody, let source):
            var lines = ["\(prefix)if \(try lower(condition, source: source))"]
            var thenBindings = bindings
            if thenBody.isEmpty {
                lines.append("\(prefix)    nothing")
            } else {
                for statement in thenBody {
                    lines.append(contentsOf: try lower(
                        statement,
                        indentation: indentation + 1,
                        bindings: &thenBindings
                    ))
                }
            }
            if !elseBody.isEmpty {
                lines.append("\(prefix)else")
                var elseBindings = bindings
                for statement in elseBody {
                    lines.append(contentsOf: try lower(
                        statement,
                        indentation: indentation + 1,
                        bindings: &elseBindings
                    ))
                }
            }
            lines.append("\(prefix)end")
            return lines

        case .loop(
            let variable,
            let start,
            let end,
            let step,
            let body,
            let source
        ):
            let name = try identifier(variable, source: source)
            let startValue = try lower(start, source: source)
            let endValue = try lower(end, source: source)
            let stepValue = try step.map { try lower($0, source: source) } ?? "1"
            var lines = ["\(prefix)for \(name) in \(startValue):\(stepValue):\(endValue)"]
            var loopBindings = bindings
            loopBindings[variable] = .immutable
            if body.isEmpty {
                lines.append("\(prefix)    nothing")
            } else {
                for statement in body {
                    lines.append(contentsOf: try lower(
                        statement,
                        indentation: indentation + 1,
                        bindings: &loopBindings
                    ))
                }
            }
            lines.append("\(prefix)end")
            return lines

        case .returnValue(let value, let source):
            if let value {
                return ["\(prefix)return \(try lower(value, source: source))"]
            }
            return ["\(prefix)return nothing"]

        case .unsupported(let text, let source):
            throw JuliaIRLoweringError(
                "Julia cannot lower unsupported statement: \(text)",
                source: source
            )
        }
    }

    private func lower(
        _ node: SemanticNode,
        source: SourceLocation
    ) throws -> String {
        switch node {
        case .literal(let literal):
            return try lower(literal)
        case .variable(let variable):
            return try identifier(variable.name, source: source)
        case .symbol(let symbol):
            if symbol == SemanticSymbols.defaultStep { return "1" }
            throw JuliaIRLoweringError(
                "Julia cannot lower bare symbol \(symbol).",
                source: source
            )
        case .application(let symbol, let arguments):
            return try lowerApplication(symbol, arguments: arguments, source: source)
        case .binding(let binder, _, _):
            throw JuliaIRLoweringError(
                "Julia lowering does not yet support binding \(binder).",
                source: source
            )
        case .attributed(let value, _):
            return try lower(value, source: source)
        case .opaque(let opaque):
            throw JuliaIRLoweringError(
                "Julia cannot lower \(opaque.kind): \(opaque.payload)",
                source: source
            )
        }
    }

    private func lower(_ literal: SemanticLiteral) throws -> String {
        switch literal {
        case .boolean(let value): return value ? "true" : "false"
        case .integer(let value): return value
        case .real(let value):
            if value == .infinity { return "Inf" }
            if value == -.infinity { return "-Inf" }
            if value.isNaN { return "NaN" }
            return String(value)
        case .string(let value):
            let data = try JSONEncoder().encode(value)
            guard let string = String(data: data, encoding: .utf8) else {
                throw JuliaIRLoweringError("Could not encode a string literal.")
            }
            return string
        }
    }

    private func lowerApplication(
        _ symbol: SymbolID,
        arguments: [SemanticNode],
        source: SourceLocation
    ) throws -> String {
        let values = try arguments.map { try lower($0, source: source) }
        if symbol.name.caseInsensitiveCompare("identity") == .orderedSame {
            guard values.count == 1 else {
                throw JuliaIRLoweringError(
                    "identity expects one dimension argument.",
                    source: source
                )
            }
            return "__difflang_identity(\(values[0]))"
        }
        let infix: String?
        switch symbol {
        case SemanticSymbols.arithmeticAdd: infix = ".+"
        case SemanticSymbols.arithmeticSubtract: infix = ".-"
        case SemanticSymbols.arithmeticMultiply: infix = ".*"
        case SemanticSymbols.arithmeticDivide: infix = "./"
        case SemanticSymbols.arithmeticRemainder: infix = ".%"
        case SemanticSymbols.arithmeticPower: infix = ".^"
        case SemanticSymbols.relationEqual: infix = "=="
        case SemanticSymbols.relationNotEqual: infix = "!="
        case SemanticSymbols.relationLess: infix = "<"
        case SemanticSymbols.relationLessEqual: infix = "<="
        case SemanticSymbols.relationGreater: infix = ">"
        case SemanticSymbols.relationGreaterEqual: infix = ">="
        case SemanticSymbols.logicAnd: infix = "&&"
        case SemanticSymbols.logicOr: infix = "||"
        default: infix = nil
        }
        if let infix {
            guard values.count >= 2 else {
                throw JuliaIRLoweringError(
                    "\(symbol) needs at least two arguments.",
                    source: source
                )
            }
            return "(" + values.joined(separator: " \(infix) ") + ")"
        }

        switch symbol {
        case SemanticSymbols.arithmeticNegate:
            return try unary("-", values: values, symbol: symbol, source: source)
        case SemanticSymbols.logicNot:
            return try unary("!", values: values, symbol: symbol, source: source)
        case SemanticSymbols.tensorMultiply:
            return try binary("*", values: values, symbol: symbol, source: source)
        case SemanticSymbols.reductionMean:
            guard values.count == 1 else {
                throw JuliaIRLoweringError("mean expects one argument.", source: source)
            }
            return "(sum(\(values[0])) / length(\(values[0])))"
        case SemanticSymbols.list:
            return "[\(values.joined(separator: ", "))]"
        case SemanticSymbols.denseTensor:
            guard arguments.count == 2,
                  case .application(let shapeSymbol, let shapeNodes) = arguments[0],
                  shapeSymbol == SemanticSymbols.list,
                  case .application(let elementSymbol, _) = arguments[1],
                  elementSymbol == SemanticSymbols.list else {
                throw JuliaIRLoweringError("Malformed dense tensor IR.", source: source)
            }
            guard shapeNodes.count <= 1 else {
                throw JuliaIRLoweringError(
                    "Julia lowering for row-major tensors is not implemented yet.",
                    source: source
                )
            }
            return values[1]
        case SemanticSymbols.calculusGradient:
            throw JuliaIRLoweringError(
                "No Julia differentiation package has been selected for gradient.",
                source: source
            )
        default:
            let name = try identifier(symbol.name, source: source)
            return "\(name)(\(values.joined(separator: ", ")))"
        }
    }

    private func unary(
        _ operation: String,
        values: [String],
        symbol: SymbolID,
        source: SourceLocation
    ) throws -> String {
        guard values.count == 1 else {
            throw JuliaIRLoweringError("\(symbol) expects one argument.", source: source)
        }
        return "(\(operation)\(values[0]))"
    }

    private func binary(
        _ operation: String,
        values: [String],
        symbol: SymbolID,
        source: SourceLocation
    ) throws -> String {
        guard values.count == 2 else {
            throw JuliaIRLoweringError("\(symbol) expects two arguments.", source: source)
        }
        return "(\(values[0]) \(operation) \(values[1]))"
    }

    private func identifier(
        _ value: String,
        source: SourceLocation
    ) throws -> String {
        guard value.range(
            of: #"^[A-Za-z_][A-Za-z0-9_]*$"#,
            options: .regularExpression
        ) != nil else {
            throw JuliaIRLoweringError(
                "'\(value)' is not a portable Julia identifier.",
                source: source
            )
        }
        return value
    }

    private static let runtimePrelude = """
    using LinearAlgebra

    function __difflang_identity(value)
        isfinite(value) && isinteger(value) && 0 <= value <= 4096 ||
            error("identity requires an integer dimension from 0 through 4096.")
        dimension = Int(value)
        Matrix{Float64}(LinearAlgebra.I, dimension, dimension)
    end

    __difflang_render(value::AbstractFloat) =
        isfinite(value) && isinteger(value) && typemin(Int) <= value <= typemax(Int) ?
            string(Int(value)) : string(value)
    __difflang_render(value) = string(value)
    """
}

public struct JuliaProgramExecutionResult: Hashable, Sendable {
    public var generatedSource: String
    public var runtimeResult: JuliaEvaluationResult

    public init(generatedSource: String, runtimeResult: JuliaEvaluationResult) {
        self.generatedSource = generatedSource
        self.runtimeResult = runtimeResult
    }
}

public struct JuliaProgramExecutor: Sendable {
    private let runtime: any JuliaRuntime
    private let lowerer: JuliaProgramLowerer

    public init(
        runtime: any JuliaRuntime = JuliaProcessRuntime(),
        lowerer: JuliaProgramLowerer = .init()
    ) {
        self.runtime = runtime
        self.lowerer = lowerer
    }

    public func run(
        _ program: DiffLangProgramIR,
        entryPoint: String? = nil
    ) async throws -> JuliaProgramExecutionResult {
        let source = try lowerer.lower(program, entryPoint: entryPoint)
        let result = try await runtime.evaluate(
            JuliaEvaluationRequest(
                source: source,
                sourceName: program.sourceName ?? "DiffLangProgram.jl"
            )
        )
        return JuliaProgramExecutionResult(
            generatedSource: source,
            runtimeResult: result
        )
    }
}
