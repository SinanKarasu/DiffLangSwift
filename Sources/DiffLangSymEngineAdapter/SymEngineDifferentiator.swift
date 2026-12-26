import CPPSymEngine
import DiffLangSwiftCore
import Foundation

public enum SymEngineDifferentiationError: Error, Hashable, Sendable {
    case unsupportedOperator(SymbolID)
    case unsupportedExpression(String)
    /// SymEngine returned something with no real scalar meaning, such as an
    /// unevaluated derivative, a complex number, or an infinity.
    case unusableResult(String)
}

extension SymEngineDifferentiationError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .unsupportedOperator(let symbol): "SymEngine differentiation does not support \(symbol)."
        case .unsupportedExpression(let text): "SymEngine differentiation does not support \(text)."
        case .unusableResult(let text): "The symbolic derivative is not a real expression: \(text)"
        }
    }
}

/// Symbolic partial derivatives of real scalar `SemanticNode` expressions.
///
/// Numbers cross into SymEngine as exact rationals. The result comes back through
/// SymEngine's printed form and DiffLang's own parser, because the Swift wrapper
/// does not expose SymEngine's expression tree.
///
/// - Important: The visionOS build of SymEngine is not thread safe. There, call
///   this from the same actor as every other use of SymEngine in the process.
public struct SymEngineDifferentiator: GeometrySymbolics {
    public init() {}

    public func derivative(of expression: SemanticNode, withRespectTo variable: String) throws -> SemanticNode {
        // SymEngine prints its constants as I, E, zoo... Renaming every variable
        // keeps a user's own `I` or `E` distinct from those.
        var names = Names()
        names.insert(variable)
        let symbolic = try lower(expression, names: &names)
        let result = try symbolic.differentiated(by: names.alias(of: variable)!)
        return try raise(result.description, names: names)
    }

    /// SymEngine's own normal form. It collects like terms and folds constants, but
    /// does not apply identities such as sin² + cos² = 1.
    public func simplified(_ expression: SemanticNode) throws -> SemanticNode {
        var names = Names()
        let symbolic = try lower(expression, names: &names)
        let forms = try [symbolic, symbolic.expanded()].map(\.description)
        return try raise(forms.min { $0.count < $1.count }!, names: names)
    }

    private struct Names {
        private(set) var originals: [String] = []
        mutating func insert(_ name: String) { if !originals.contains(name) { originals.append(name) } }
        func alias(of name: String) -> String? { originals.firstIndex(of: name).map { "v\($0)" } }
        func original(of alias: String) -> String? {
            originals.indices.first { "v\($0)" == alias }.map { originals[$0] }
        }
    }

    // MARK: SemanticNode → SymEngine

    private func lower(_ node: SemanticNode, names: inout Names) throws -> Basic {
        switch node {
        case .literal(.integer(let digits)):
            return try exactNumber(digits)
        case .literal(.real(let value)):
            return try exactNumber(String(value))
        case .attributed(let value, let attributes):
            for attribute in attributes {
                if attribute.key == SemanticSymbols.literalSpelling, case .literal(.string(let digits)) = attribute.value {
                    return try exactNumber(digits)
                }
                guard attribute.key.dictionary == "metadata" else {
                    throw SymEngineDifferentiationError.unsupportedExpression("a named argument")
                }
            }
            return try lower(value, names: &names)
        case .variable(let variable):
            // A parameter that reuses the name `pi` is a variable, not the constant.
            if names.alias(of: variable.name) == nil, GeometryBuiltins.constant(named: variable.name) != nil {
                return try Basic.pi()
            }
            names.insert(variable.name)
            return try Basic.symbol(names.alias(of: variable.name)!)
        case .application(let symbol, let arguments):
            var operands: [Basic] = []
            for argument in arguments { operands.append(try lower(argument, names: &names)) }
            return try apply(symbol, operands)
        case .literal, .symbol, .binding, .opaque:
            throw SymEngineDifferentiationError.unsupportedExpression("a non-numeric expression")
        }
    }

    private func apply(_ symbol: SymbolID, _ x: [Basic]) throws -> Basic {
        switch (symbol, x.count) {
        case (SemanticSymbols.arithmeticAdd, 2...): return try x.dropFirst().reduce(x[0]) { try $0 + $1 }
        case (SemanticSymbols.arithmeticMultiply, 2...): return try x.dropFirst().reduce(x[0]) { try $0 * $1 }
        case (SemanticSymbols.arithmeticSubtract, 2): return try x[0] - x[1]
        case (SemanticSymbols.arithmeticDivide, 2): return try x[0] / x[1]
        case (SemanticSymbols.arithmeticPower, 2): return try x[0].pow(x[1])
        case (SemanticSymbols.arithmeticNegate, 1): return try x[0].negated()
        case (SemanticSymbols.arithmeticPositive, 1): return x[0]
        case (SemanticSymbols.elementarySine, 1): return try Basic.sin(x[0])
        case (SemanticSymbols.elementaryCosine, 1): return try Basic.cos(x[0])
        case (SemanticSymbols.elementaryTangent, 1): return try Basic.tan(x[0])
        case (SemanticSymbols.elementaryHyperbolicSine, 1): return try Basic.sinh(x[0])
        case (SemanticSymbols.elementaryHyperbolicCosine, 1): return try Basic.cosh(x[0])
        case (SemanticSymbols.elementaryHyperbolicTangent, 1): return try Basic.tanh(x[0])
        case (SemanticSymbols.elementaryArcSine, 1): return try Basic.asin(x[0])
        case (SemanticSymbols.elementaryArcCosine, 1): return try Basic.acos(x[0])
        case (SemanticSymbols.elementaryArcTangent, 1): return try Basic.atan(x[0])
        case (SemanticSymbols.elementaryExponential, 1): return try Basic.exp(x[0])
        case (SemanticSymbols.elementaryLogarithm, 1): return try Basic.log(x[0])
        case (SemanticSymbols.elementarySquareRoot, 1): return try Basic.sqrt(x[0])
        case (SemanticSymbols.elementaryAbsoluteValue, 1):
            // SymEngine leaves d|x| unevaluated. For real x, |x| = √(x²), whose
            // derivative is x/√(x²): the sign of x, and undefined at zero.
            return try Basic.sqrt(x[0].pow(Basic.integer(2)))
        case (SemanticSymbols.elementaryArcTangent2, 2):
            // Half-angle form: atan2(y, x) = 2 atan(y / (√(x² + y²) + x)), valid
            // everywhere except the branch cut, where atan2 itself jumps.
            let two = try Basic.integer(2)
            let radius = try Basic.sqrt(x[0].pow(two) + x[1].pow(two))
            return try two * Basic.atan(x[0] / (radius + x[1]))
        default: throw SymEngineDifferentiationError.unsupportedOperator(symbol)
        }
    }

    /// Converts decimal text such as `1.25e-3` to the rational it denotes.
    private func exactNumber(_ text: String) throws -> Basic {
        let parts = text.lowercased().split(separator: "e", omittingEmptySubsequences: false)
        let mantissa = parts[0].split(separator: ".", omittingEmptySubsequences: false)
        let fraction = mantissa.count > 1 ? mantissa[1] : ""
        var digits = String(mantissa[0] + fraction)
        let isNegative = digits.hasPrefix("-")
        if isNegative { digits.removeFirst() }
        guard parts.count <= 2, mantissa.count <= 2, !digits.isEmpty,
              digits.allSatisfy({ $0.isASCII && $0.isNumber }),
              let exponent = parts.count == 2 ? Int(parts[1]) : 0, abs(exponent) <= 400 else {
            throw SymEngineDifferentiationError.unsupportedExpression("the literal \(text)")
        }
        // SymEngine's parser reads digits with a leading zero as a floating number.
        digits = String(digits.drop { $0 == "0" })
        if digits.isEmpty { return try Basic.integer(0) }
        let shift = exponent - fraction.count
        let power = "1" + String(repeating: "0", count: abs(shift))
        let magnitude = try shift < 0
            ? Basic.parse(digits) / Basic.parse(power)
            : Basic.parse(digits) * Basic.parse(power)
        return isNegative ? try magnitude.negated() : magnitude
    }

    // MARK: SymEngine → SemanticNode

    private func raise(_ text: String, names: Names) throws -> SemanticNode {
        let source = text.replacingOccurrences(of: "**", with: "^")
        guard let program = try? GeometryProgramParser().parse(source), program.statements.count == 1,
              case .expression(let node) = program.statements[0].form else {
            throw SymEngineDifferentiationError.unusableResult(text)
        }
        return try restore(node, names: names, text: text)
    }

    private func restore(_ node: SemanticNode, names: Names, text: String) throws -> SemanticNode {
        func restored(_ node: SemanticNode) throws -> SemanticNode {
            try restore(node, names: names, text: text)
        }
        switch node {
        case .literal(.integer), .literal(.real), .attributed(.literal, _):
            return node
        case .variable(let variable):
            if let original = names.original(of: variable.name) { return .variable(original) }
            if variable.name == "pi" { return node }
            if variable.name == "E" { return .application(SemanticSymbols.elementaryExponential, .integer(1)) }
            throw SymEngineDifferentiationError.unusableResult(text)
        case .application(SemanticSymbols.geometryApply, let call):
            // Reciprocal functions appear when SymEngine shifts an argument by π/2.
            guard call.count == 2, case .variable(let name) = call[0] else { break }
            let x = try restored(call[1])
            let reciprocal: SymbolID
            switch name.name {
            case "cot": reciprocal = SemanticSymbols.elementaryTangent
            case "sec": reciprocal = SemanticSymbols.elementaryCosine
            case "csc": reciprocal = SemanticSymbols.elementarySine
            case "coth": reciprocal = SemanticSymbols.elementaryHyperbolicTangent
            case "sech": reciprocal = SemanticSymbols.elementaryHyperbolicCosine
            case "csch": reciprocal = SemanticSymbols.elementaryHyperbolicSine
            default: throw SymEngineDifferentiationError.unusableResult(text)
            }
            return .application(SemanticSymbols.arithmeticDivide, .integer(1), .application(reciprocal, x))
        case .application(let symbol, let arguments):
            return .application(operator: symbol, arguments: try arguments.map(restored))
        default: break
        }
        throw SymEngineDifferentiationError.unusableResult(text)
    }
}
