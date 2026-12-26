import Foundation

/// Portable reference semantics for executable DiffLang IR.
///
/// This interpreter deliberately depends only on the Swift standard library
/// and Foundation. It is suitable for macOS, iOS, and visionOS and serves as
/// the behavioral oracle against which optimized or foreign runtimes can be
/// tested.
public struct DiffLangReferenceInterpreter: Sendable {
    public static let descriptor = DiffLangRuntimeDescriptor(
        id: "org.difflang.runtime.reference",
        displayName: "DiffLang Swift Reference Interpreter",
        capabilities: [
            .scalarArithmetic,
            .functions,
            .controlFlow,
            .tensorValues,
            .tensorContraction,
            .numericalDifferentiation,
            .cooperativeCancellation
        ]
    )

    private let program: DiffLangProgramIR
    private let initialBindings: [String: DiffLangValue]
    private let modules: [String: DiffLangModuleIR]
    private var output: [String] = []
    private var diagnostics: [DiffLangExecutionDiagnostic] = []
    private var events: [DiffLangExecutionEvent] = []
    private var eventID = 0
    private var callDepth = 0
    private var capturedVariables: [String: DiffLangValue] = [:]

    public init(
        program: DiffLangProgramIR,
        bindings: [String: DiffLangValue] = [:]
    ) {
        self.program = program
        initialBindings = bindings
        modules = Dictionary(
            program.modules.map { ($0.name.lowercased(), $0) },
            uniquingKeysWith: { first, _ in first }
        )
    }

    public mutating func run(entryPoint: String? = nil) -> DiffLangExecutionResult {
        let requested = entryPoint?.trimmingCharacters(in: .whitespacesAndNewlines)
        let entryModule: DiffLangModuleIR?
        if let requested, !requested.isEmpty {
            entryModule = modules[requested.lowercased()]
        } else {
            entryModule = program.modules.first(where: { $0.kind == .program })
        }

        guard let entryModule else {
            let name = requested.flatMap { $0.isEmpty ? nil : $0 } ?? "<program>"
            return failedResult(
                message: "Entry point '\(name)' was not found.",
                source: .unknown
            )
        }

        emit(.runStarted, "Running \(entryModule.name)", module: entryModule.name)

        do {
            _ = try invoke(
                entryModule.name,
                arguments: [],
                source: entryModule.source
            )
            try checkCancellation(source: entryModule.source)
            emit(.runFinished, "Run completed", module: entryModule.name)
            return result(status: .completed)
        } catch is CancellationError {
            emit(.runStopped, "Run interrupted", module: entryModule.name)
            return result(status: .stopped)
        } catch let problem as DiffLangRuntimeError {
            diagnostics.append(
                DiffLangExecutionDiagnostic(
                    message: problem.message,
                    source: problem.source
                )
            )
            emit(
                .failure,
                problem.message,
                source: problem.source,
                module: entryModule.name
            )
            return result(status: .failed)
        } catch {
            return failedResult(message: error.localizedDescription, source: .unknown)
        }
    }

    private func result(status: DiffLangExecutionStatus) -> DiffLangExecutionResult {
        DiffLangExecutionResult(
            status: status,
            output: output,
            diagnostics: diagnostics,
            events: events,
            variables: capturedVariables
        )
    }

    private mutating func failedResult(
        message: String,
        source: SourceLocation
    ) -> DiffLangExecutionResult {
        diagnostics.append(
            DiffLangExecutionDiagnostic(message: message, source: source)
        )
        emit(.failure, message, source: source)
        return result(status: .failed)
    }

    private mutating func invoke(
        _ name: String,
        arguments: [DiffLangValue],
        source: SourceLocation
    ) throws -> DiffLangValue {
        try checkCancellation(source: source)

        if let builtin = try invokeBuiltin(name, arguments: arguments, source: source) {
            return builtin
        }

        guard let module = modules[name.lowercased()] else {
            throw DiffLangRuntimeError(
                "Unknown function or subroutine '\(name)'.",
                source: source
            )
        }
        guard module.parameters.count == arguments.count else {
            throw DiffLangRuntimeError(
                "'\(module.name)' expects \(module.parameters.count) argument(s), got \(arguments.count).",
                source: source
            )
        }
        guard callDepth < 256 else {
            throw DiffLangRuntimeError(
                "Maximum call depth exceeded in '\(module.name)'.",
                source: source
            )
        }

        callDepth += 1
        defer { callDepth -= 1 }

        var scope = module.kind == .program ? initialBindings : [:]
        var mutabilities = Dictionary(
            uniqueKeysWithValues: scope.keys.map {
                ($0, DiffLangBindingMutability.immutable)
            }
        )
        for (parameter, argument) in zip(module.parameters, arguments) {
            scope[parameter] = argument
            mutabilities[parameter] = .immutable
        }
        emit(
            .moduleEntered,
            "Enter \(module.kind.rawValue) \(module.name)",
            source: module.source,
            module: module.name
        )

        let flow = try execute(
            module.body,
            scope: &scope,
            mutabilities: &mutabilities,
            module: module
        )
        let value: DiffLangValue
        switch flow {
        case .next:
            value = module.kind == .function
                ? scope[module.name] ?? scope[module.name.lowercased()] ?? .void
                : .void
        case .returned(let returned):
            value = returned
        }

        if module.kind == .program {
            capturedVariables = scope
        }
        emit(
            .moduleExited,
            "Exit \(module.name) -> \(value.description)",
            source: module.source,
            module: module.name
        )
        return value
    }

    private mutating func execute(
        _ statements: [DiffLangStatementIR],
        scope: inout [String: DiffLangValue],
        mutabilities: inout [String: DiffLangBindingMutability],
        module: DiffLangModuleIR
    ) throws -> RuntimeFlow {
        for statement in statements {
            try checkCancellation(source: statement.source)
            emit(
                .statementWillExecute,
                statementDescription(statement),
                source: statement.source,
                module: module.name
            )
            let flow = try execute(
                statement,
                scope: &scope,
                mutabilities: &mutabilities,
                module: module
            )
            if case .returned = flow { return flow }
        }
        return .next
    }

    private mutating func execute(
        _ statement: DiffLangStatementIR,
        scope: inout [String: DiffLangValue],
        mutabilities: inout [String: DiffLangBindingMutability],
        module: DiffLangModuleIR
    ) throws -> RuntimeFlow {
        switch statement {
        case .binding(let name, let mutability, let expression, let source):
            try validateBindingName(name, source: source)
            guard mutabilities[name] == nil else {
                throw DiffLangRuntimeError(
                    "The name '\(name)' is already declared in this scope.",
                    source: source
                )
            }
            let value = try evaluate(expression, scope: &scope, source: source)
            scope[name] = value
            mutabilities[name] = mutability
            emit(
                .variableChanged,
                "\(mutability.sourceKeyword) \(name) = \(value.description)",
                source: source,
                module: module.name
            )
            return .next

        case .assignment(let target, let operation, let expression, let source):
            try validateBindingName(target, source: source)
            guard let mutability = mutabilities[target] else {
                throw DiffLangRuntimeError(
                    "Assignment to '\(target)' requires a prior 'var \(target) = ...' declaration.",
                    source: source
                )
            }
            guard mutability == .mutable else {
                throw DiffLangRuntimeError(
                    "Cannot assign to immutable let binding '\(target)'.",
                    source: source
                )
            }
            let incoming = try evaluate(expression, scope: &scope, source: source)
            let value = try assignmentValue(
                old: scope[target],
                incoming: incoming,
                operation: operation,
                source: source
            )
            scope[target] = value
            emit(
                .variableChanged,
                "\(target) = \(value.description)",
                source: source,
                module: module.name
            )
            return .next

        case .output(let expressions, let source):
            var values: [DiffLangValue] = []
            for expression in expressions {
                values.append(try evaluate(expression, scope: &scope, source: source))
            }
            let line = values.map(\.description).joined(separator: " ")
            output.append(line)
            emit(.output, line, source: source, module: module.name)
            return .next

        case .evaluate(let expression, let source):
            _ = try evaluate(expression, scope: &scope, source: source)
            return .next

        case .conditional(let condition, let thenBody, let elseBody, let source):
            let value = try evaluate(condition, scope: &scope, source: source)
            let selected = try truth(value, source: source) ? thenBody : elseBody
            return try execute(
                selected,
                scope: &scope,
                mutabilities: &mutabilities,
                module: module
            )

        case .loop(
            let variable,
            let startExpression,
            let endExpression,
            let stepExpression,
            let body,
            let source
        ):
            let start = try number(
                evaluate(startExpression, scope: &scope, source: source),
                source: source
            )
            let end = try number(
                evaluate(endExpression, scope: &scope, source: source),
                source: source
            )
            let step: Double
            if let stepExpression {
                step = try number(
                    evaluate(stepExpression, scope: &scope, source: source),
                    source: source
                )
            } else {
                step = 1
            }
            guard step != 0 else {
                throw DiffLangRuntimeError("A for-loop step cannot be zero.", source: source)
            }

            let previousValue = scope[variable]
            let previousMutability = mutabilities[variable]
            defer {
                scope[variable] = previousValue
                mutabilities[variable] = previousMutability
            }
            mutabilities[variable] = .immutable

            var current = start
            while step > 0 ? current <= end : current >= end {
                scope[variable] = .real(current)
                let flow = try execute(
                    body,
                    scope: &scope,
                    mutabilities: &mutabilities,
                    module: module
                )
                if case .returned = flow { return flow }
                current += step
                try checkCancellation(source: source)
            }
            return .next

        case .returnValue(let expression, let source):
            guard let expression else { return .returned(.void) }
            return .returned(try evaluate(expression, scope: &scope, source: source))

        case .unsupported(let text, let source):
            throw DiffLangRuntimeError("Unsupported statement: \(text)", source: source)
        }
    }

    private mutating func evaluate(
        _ node: SemanticNode,
        scope: inout [String: DiffLangValue],
        source: SourceLocation
    ) throws -> DiffLangValue {
        switch node {
        case .literal(let literal):
            return try value(of: literal, source: source)

        case .variable(let variable):
            guard let value = scope[variable.name] else {
                throw DiffLangRuntimeError(
                    "Undefined variable '\(variable.name)'.",
                    source: source
                )
            }
            return value

        case .symbol(let symbol):
            if symbol == SemanticSymbols.defaultStep { return .real(1) }
            throw DiffLangRuntimeError("A bare symbol cannot be evaluated: \(symbol).", source: source)

        case .application(let symbol, let arguments):
            return try evaluateApplication(
                symbol,
                arguments: arguments,
                scope: &scope,
                source: source
            )

        case .binding(let binder, _, _):
            throw DiffLangRuntimeError(
                "The reference runtime does not yet execute binding \(binder).",
                source: source
            )

        case .attributed(let value, _):
            return try evaluate(value, scope: &scope, source: source)

        case .opaque(let opaque):
            throw DiffLangRuntimeError(
                "Cannot execute \(opaque.kind): \(opaque.payload)",
                source: source
            )
        }
    }

    private mutating func evaluateApplication(
        _ symbol: SymbolID,
        arguments: [SemanticNode],
        scope: inout [String: DiffLangValue],
        source: SourceLocation
    ) throws -> DiffLangValue {
        if symbol == SemanticSymbols.logicAnd || symbol == SemanticSymbols.logicOr {
            try requireArity(arguments, count: 2, symbol: symbol, source: source)
            let left = try evaluate(arguments[0], scope: &scope, source: source)
            if symbol == SemanticSymbols.logicAnd, !(try truth(left, source: source)) {
                return .boolean(false)
            }
            if symbol == SemanticSymbols.logicOr, try truth(left, source: source) {
                return .boolean(true)
            }
            let right = try evaluate(arguments[1], scope: &scope, source: source)
            return .boolean(try truth(right, source: source))
        }

        if symbol == SemanticSymbols.calculusGradient {
            return try evaluateGradient(arguments, scope: &scope, source: source)
        }
        if symbol == SemanticSymbols.denseTensor {
            return try evaluateDenseTensor(arguments, scope: &scope, source: source)
        }

        var values: [DiffLangValue] = []
        for argument in arguments {
            values.append(try evaluate(argument, scope: &scope, source: source))
        }

        switch symbol {
        case SemanticSymbols.list:
            return .tuple(values)
        case SemanticSymbols.arithmeticAdd:
            return try fold(values, symbol: symbol, source: source, using: +)
        case SemanticSymbols.arithmeticSubtract:
            try requireArity(values, count: 2, symbol: symbol, source: source)
            return try pointwise(values[0], values[1], source: source, using: -)
        case SemanticSymbols.arithmeticMultiply:
            return try fold(values, symbol: symbol, source: source, using: *)
        case SemanticSymbols.arithmeticDivide:
            try requireArity(values, count: 2, symbol: symbol, source: source)
            return try pointwise(values[0], values[1], source: source) { left, right in
                guard right != 0 else {
                    throw DiffLangRuntimeError("Division by zero.", source: source)
                }
                return left / right
            }
        case SemanticSymbols.arithmeticRemainder:
            try requireArity(values, count: 2, symbol: symbol, source: source)
            let divisor = try number(values[1], source: source)
            guard divisor != 0 else {
                throw DiffLangRuntimeError("Division by zero.", source: source)
            }
            return .real(
                try number(values[0], source: source)
                    .truncatingRemainder(dividingBy: divisor)
            )
        case SemanticSymbols.arithmeticPower:
            try requireArity(values, count: 2, symbol: symbol, source: source)
            return try pointwise(values[0], values[1], source: source, using: pow)
        case SemanticSymbols.arithmeticNegate:
            try requireArity(values, count: 1, symbol: symbol, source: source)
            return try scale(values[0], by: -1, source: source)
        case SemanticSymbols.elementarySquareRoot:
            return try invoke("sqrt", arguments: values, source: source)
        case SemanticSymbols.elementaryLogarithm:
            return try invoke("log", arguments: values, source: source)
        case SemanticSymbols.elementaryAbsoluteValue:
            return try invoke("abs", arguments: values, source: source)
        case SemanticSymbols.relationEqual:
            try requireArity(values, count: 2, symbol: symbol, source: source)
            return .boolean(values[0] == values[1])
        case SemanticSymbols.relationNotEqual:
            try requireArity(values, count: 2, symbol: symbol, source: source)
            return .boolean(values[0] != values[1])
        case SemanticSymbols.relationLess:
            return try comparison(values, symbol: symbol, source: source, using: <)
        case SemanticSymbols.relationLessEqual:
            return try comparison(values, symbol: symbol, source: source, using: <=)
        case SemanticSymbols.relationGreater:
            return try comparison(values, symbol: symbol, source: source, using: >)
        case SemanticSymbols.relationGreaterEqual:
            return try comparison(values, symbol: symbol, source: source, using: >=)
        case SemanticSymbols.logicNot:
            try requireArity(values, count: 1, symbol: symbol, source: source)
            return .boolean(!(try truth(values[0], source: source)))
        case SemanticSymbols.tensorMultiply:
            try requireArity(values, count: 2, symbol: symbol, source: source)
            return try contract(values[0], values[1], source: source)
        case SemanticSymbols.reductionMean:
            try requireArity(values, count: 1, symbol: symbol, source: source)
            guard case .tensor(let tensor) = values[0], !tensor.elements.isEmpty else {
                throw DiffLangRuntimeError("mean requires a nonempty tensor.", source: source)
            }
            return .real(tensor.elements.reduce(0, +) / Double(tensor.elements.count))
        default:
            return try invoke(symbol.name, arguments: values, source: source)
        }
    }

    private func value(
        of literal: SemanticLiteral,
        source: SourceLocation
    ) throws -> DiffLangValue {
        switch literal {
        case .boolean(let value):
            return .boolean(value)
        case .integer(let value):
            guard Double(value) != nil else {
                throw DiffLangRuntimeError("Invalid integer '\(value)'.", source: source)
            }
            return .integer(value)
        case .real(let value):
            return .real(value)
        case .string(let value):
            return .string(value)
        }
    }

    private mutating func evaluateDenseTensor(
        _ arguments: [SemanticNode],
        scope: inout [String: DiffLangValue],
        source: SourceLocation
    ) throws -> DiffLangValue {
        try requireArity(
            arguments,
            count: 2,
            symbol: SemanticSymbols.denseTensor,
            source: source
        )
        let shapeValue = try evaluate(arguments[0], scope: &scope, source: source)
        let elementValue = try evaluate(arguments[1], scope: &scope, source: source)
        guard case .tuple(let shapeValues) = shapeValue,
              case .tuple(let elementValues) = elementValue else {
            throw DiffLangRuntimeError("Malformed dense tensor IR.", source: source)
        }
        let shape = try shapeValues.map { value -> Int in
            let dimension = try number(value, source: source)
            guard dimension >= 0, dimension.rounded() == dimension else {
                throw DiffLangRuntimeError(
                    "Tensor dimensions must be nonnegative integers.",
                    source: source
                )
            }
            return Int(dimension)
        }
        let elements = try elementValues.map { try number($0, source: source) }
        return .tensor(try DiffLangTensorValue(shape: shape, elements: elements))
    }

    private mutating func evaluateGradient(
        _ arguments: [SemanticNode],
        scope: inout [String: DiffLangValue],
        source: SourceLocation
    ) throws -> DiffLangValue {
        try requireArity(
            arguments,
            count: 2,
            symbol: SemanticSymbols.calculusGradient,
            source: source
        )
        guard case .variable(let variable) = arguments[0],
              let original = scope[variable.name] else {
            throw DiffLangRuntimeError(
                "gradient requires a bound variable as its first argument.",
                source: source
            )
        }

        let epsilon = 1e-6
        defer { scope[variable.name] = original }

        switch original {
        case .real(let value):
            scope[variable.name] = .real(value + epsilon)
            let upper = try number(
                evaluate(arguments[1], scope: &scope, source: source),
                source: source
            )
            scope[variable.name] = .real(value - epsilon)
            let lower = try number(
                evaluate(arguments[1], scope: &scope, source: source),
                source: source
            )
            return .real((upper - lower) / (2 * epsilon))

        case .tensor(let tensor):
            var gradient = Array(repeating: 0.0, count: tensor.elements.count)
            for index in tensor.elements.indices {
                try checkCancellation(source: source)
                var upperTensor = tensor
                upperTensor.elements[index] += epsilon
                scope[variable.name] = .tensor(upperTensor)
                let upper = try number(
                    evaluate(arguments[1], scope: &scope, source: source),
                    source: source
                )

                var lowerTensor = tensor
                lowerTensor.elements[index] -= epsilon
                scope[variable.name] = .tensor(lowerTensor)
                let lower = try number(
                    evaluate(arguments[1], scope: &scope, source: source),
                    source: source
                )
                gradient[index] = (upper - lower) / (2 * epsilon)
            }
            return .tensor(
                try DiffLangTensorValue(shape: tensor.shape, elements: gradient)
            )

        default:
            throw DiffLangRuntimeError(
                "gradient supports real scalars and dense real tensors.",
                source: source
            )
        }
    }

    private func fold(
        _ values: [DiffLangValue],
        symbol: SymbolID,
        source: SourceLocation,
        using operation: (Double, Double) throws -> Double
    ) throws -> DiffLangValue {
        guard values.count >= 2, let first = values.first else {
            throw DiffLangRuntimeError(
                "\(symbol) expects at least two arguments.",
                source: source
            )
        }
        return try values.dropFirst().reduce(first) { partial, value in
            try pointwise(partial, value, source: source, using: operation)
        }
    }

    private func pointwise(
        _ left: DiffLangValue,
        _ right: DiffLangValue,
        source: SourceLocation,
        using operation: (Double, Double) throws -> Double
    ) throws -> DiffLangValue {
        switch (left, right) {
        case (.tensor(let lhs), .tensor(let rhs)):
            guard lhs.shape == rhs.shape else {
                throw DiffLangRuntimeError(
                    "Pointwise tensor shapes differ: \(lhs.shape) and \(rhs.shape).",
                    source: source
                )
            }
            return .tensor(
                try DiffLangTensorValue(
                    shape: lhs.shape,
                    elements: try zip(lhs.elements, rhs.elements).map(operation)
                )
            )
        case (.tensor(let tensor), _):
            let scalar = try number(right, source: source)
            return .tensor(
                try DiffLangTensorValue(
                    shape: tensor.shape,
                    elements: try tensor.elements.map { try operation($0, scalar) }
                )
            )
        case (_, .tensor(let tensor)):
            let scalar = try number(left, source: source)
            return .tensor(
                try DiffLangTensorValue(
                    shape: tensor.shape,
                    elements: try tensor.elements.map { try operation(scalar, $0) }
                )
            )
        default:
            return .real(
                try operation(
                    number(left, source: source),
                    number(right, source: source)
                )
            )
        }
    }

    private func scale(
        _ value: DiffLangValue,
        by scalar: Double,
        source: SourceLocation
    ) throws -> DiffLangValue {
        try pointwise(value, .real(scalar), source: source, using: *)
    }

    private func comparison(
        _ values: [DiffLangValue],
        symbol: SymbolID,
        source: SourceLocation,
        using predicate: (Double, Double) -> Bool
    ) throws -> DiffLangValue {
        try requireArity(values, count: 2, symbol: symbol, source: source)
        return .boolean(
            predicate(
                try number(values[0], source: source),
                try number(values[1], source: source)
            )
        )
    }

    private func contract(
        _ left: DiffLangValue,
        _ right: DiffLangValue,
        source: SourceLocation
    ) throws -> DiffLangValue {
        guard case .tensor(let lhs) = left, case .tensor(let rhs) = right else {
            throw DiffLangRuntimeError(
                "Tensor contraction requires two tensors.",
                source: source
            )
        }

        if lhs.shape.count == 1, rhs.shape.count == 1 {
            guard lhs.shape[0] == rhs.shape[0] else {
                throw DiffLangRuntimeError("Vector dimensions do not match.", source: source)
            }
            return .real(zip(lhs.elements, rhs.elements).reduce(0) { $0 + $1.0 * $1.1 })
        }

        if lhs.shape.count == 2, rhs.shape.count == 1 {
            let rows = lhs.shape[0]
            let columns = lhs.shape[1]
            guard columns == rhs.shape[0] else {
                throw DiffLangRuntimeError(
                    "Matrix and vector dimensions do not match.",
                    source: source
                )
            }
            var elements = Array(repeating: 0.0, count: rows)
            for row in 0 ..< rows {
                for column in 0 ..< columns {
                    elements[row] += lhs.elements[row * columns + column] * rhs.elements[column]
                }
            }
            return .tensor(
                try DiffLangTensorValue(shape: [rows], elements: elements)
            )
        }

        if lhs.shape.count == 2, rhs.shape.count == 2 {
            let rows = lhs.shape[0]
            let shared = lhs.shape[1]
            let columns = rhs.shape[1]
            guard shared == rhs.shape[0] else {
                throw DiffLangRuntimeError("Matrix dimensions do not match.", source: source)
            }
            var elements = Array(repeating: 0.0, count: rows * columns)
            for row in 0 ..< rows {
                for column in 0 ..< columns {
                    for inner in 0 ..< shared {
                        elements[row * columns + column] +=
                            lhs.elements[row * shared + inner]
                            * rhs.elements[inner * columns + column]
                    }
                }
            }
            return .tensor(
                try DiffLangTensorValue(
                    shape: [rows, columns],
                    elements: elements
                )
            )
        }

        throw DiffLangRuntimeError(
            "Tensor contraction does not support ranks \(lhs.shape.count) and \(rhs.shape.count).",
            source: source
        )
    }

    private func assignmentValue(
        old: DiffLangValue?,
        incoming: DiffLangValue,
        operation: String,
        source: SourceLocation
    ) throws -> DiffLangValue {
        if operation == "=" { return incoming }
        guard let old else {
            throw DiffLangRuntimeError(
                "Compound assignment requires an existing value.",
                source: source
            )
        }
        switch operation {
        case "+=": return try pointwise(old, incoming, source: source, using: +)
        case "-=": return try pointwise(old, incoming, source: source, using: -)
        case "*=": return try pointwise(old, incoming, source: source, using: *)
        default:
            throw DiffLangRuntimeError(
                "Unsupported assignment operator '\(operation)'.",
                source: source
            )
        }
    }

    private func validateBindingName(
        _ name: String,
        source: SourceLocation
    ) throws {
        guard name.range(
            of: #"^[A-Za-z_][A-Za-z0-9_$]*$"#,
            options: .regularExpression
        ) != nil else {
            throw DiffLangRuntimeError(
                "Unsupported binding name '\(name)'.",
                source: source
            )
        }
    }

    private func invokeBuiltin(
        _ name: String,
        arguments: [DiffLangValue],
        source: SourceLocation
    ) throws -> DiffLangValue? {
        let normalized = name.lowercased()
        if normalized == "identity" {
            guard arguments.count == 1 else {
                throw DiffLangRuntimeError(
                    "Builtin '\(name)' received the wrong number of arguments.",
                    source: source
                )
            }
            let dimensionValue = try number(arguments[0], source: source)
            guard dimensionValue >= 0,
                  dimensionValue.rounded() == dimensionValue,
                  dimensionValue <= 4_096 else {
                throw DiffLangRuntimeError(
                    "identity requires an integer dimension from 0 through 4096.",
                    source: source
                )
            }
            let dimension = Int(dimensionValue)
            var elements = Array(
                repeating: 0.0,
                count: dimension * dimension
            )
            for index in 0..<dimension {
                elements[index * dimension + index] = 1
            }
            return .tensor(
                try DiffLangTensorValue(
                    shape: [dimension, dimension],
                    elements: elements
                )
            )
        }
        let expectedCount: Int
        switch normalized {
        case "sqrt", "log", "sin", "cos", "abs": expectedCount = 1
        case "pow", "min", "max": expectedCount = 2
        default: return nil
        }
        guard arguments.count == expectedCount else {
            throw DiffLangRuntimeError(
                "Builtin '\(name)' received the wrong number of arguments.",
                source: source
            )
        }
        let numbers = try arguments.map { try number($0, source: source) }
        switch normalized {
        case "sqrt": return .real(sqrt(numbers[0]))
        case "log": return .real(log(numbers[0]))
        case "sin": return .real(sin(numbers[0]))
        case "cos": return .real(cos(numbers[0]))
        case "abs": return .real(abs(numbers[0]))
        case "pow": return .real(pow(numbers[0], numbers[1]))
        case "min": return .real(min(numbers[0], numbers[1]))
        case "max": return .real(max(numbers[0], numbers[1]))
        default: return nil
        }
    }

    private func number(
        _ value: DiffLangValue,
        source: SourceLocation
    ) throws -> Double {
        switch value {
        case .real(let number):
            return number
        case .integer(let text):
            guard let number = Double(text) else {
                throw DiffLangRuntimeError("Invalid integer '\(text)'.", source: source)
            }
            return number
        default:
            throw DiffLangRuntimeError(
                "Expected a number, got '\(value.description)'.",
                source: source
            )
        }
    }

    private func truth(
        _ value: DiffLangValue,
        source: SourceLocation
    ) throws -> Bool {
        switch value {
        case .boolean(let value): return value
        case .real(let value): return value != 0
        case .integer(let value): return value != "0"
        case .string(let value): return !value.isEmpty
        case .tensor, .tuple, .void:
            throw DiffLangRuntimeError(
                "\(value.description) cannot be used as a condition.",
                source: source
            )
        }
    }

    private func requireArity<T>(
        _ arguments: [T],
        count: Int,
        symbol: SymbolID,
        source: SourceLocation
    ) throws {
        guard arguments.count == count else {
            throw DiffLangRuntimeError(
                "\(symbol) expects \(count) argument(s), got \(arguments.count).",
                source: source
            )
        }
    }

    private func checkCancellation(source: SourceLocation) throws {
        if Task.isCancelled { throw CancellationError() }
    }

    private mutating func emit(
        _ kind: DiffLangExecutionEventKind,
        _ message: String,
        source: SourceLocation = .unknown,
        module: String? = nil
    ) {
        eventID += 1
        events.append(
            DiffLangExecutionEvent(
                id: eventID,
                kind: kind,
                message: message,
                source: source,
                module: module
            )
        )
    }

    private func statementDescription(_ statement: DiffLangStatementIR) -> String {
        switch statement {
        case .binding(let name, let mutability, _, _):
            return "\(mutability.sourceKeyword) \(name) = ..."
        case .assignment(let target, let operation, _, _): return "\(target) \(operation) ..."
        case .output: return "print ..."
        case .evaluate: return "evaluate ..."
        case .conditional: return "if ..."
        case .loop(let variable, _, _, _, _, _): return "for \(variable) ..."
        case .returnValue: return "return ..."
        case .unsupported(let text, _): return text
        }
    }
}

private enum RuntimeFlow {
    case next
    case returned(DiffLangValue)
}
