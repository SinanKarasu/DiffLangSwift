import Foundation

public extension SemanticNode {
    /// Scalar formulas in canonical geometry syntax, such as `a*b*cos(b*x)`, with
    /// only the parentheses the parser needs. Nil if the node contains anything
    /// other than elementary scalar operations.
    var formulaText: String? { FormulaPrinter.print(self)?.text }
}

private enum FormulaPrinter {
    /// Higher binds tighter. A literal or call never needs parentheses.
    enum Precedence: Int { case sum, product, negation, power, atom }

    private static let elementary: Set<SymbolID> = [
        SemanticSymbols.elementarySine, SemanticSymbols.elementaryCosine, SemanticSymbols.elementaryTangent,
        SemanticSymbols.elementarySquareRoot, SemanticSymbols.elementaryExponential,
        SemanticSymbols.elementaryLogarithm, SemanticSymbols.elementaryAbsoluteValue,
        SemanticSymbols.elementaryHyperbolicSine, SemanticSymbols.elementaryHyperbolicCosine,
        SemanticSymbols.elementaryHyperbolicTangent, SemanticSymbols.elementaryArcSine,
        SemanticSymbols.elementaryArcCosine, SemanticSymbols.elementaryArcTangent,
        SemanticSymbols.elementaryArcTangent2
    ]

    static func print(_ node: SemanticNode) -> (text: String, precedence: Precedence)? {
        func number(_ text: String) -> (String, Precedence) { (text, text.hasPrefix("-") ? .negation : .atom) }
        func operand(_ node: SemanticNode, _ minimum: Precedence) -> String? {
            guard let (text, precedence) = print(node) else { return nil }
            return precedence.rawValue < minimum.rawValue ? "(\(text))" : text
        }
        switch node {
        case .literal(.integer(let digits)): return number(digits)
        case .literal(.real(let value)): return value.isFinite ? number(String(value)) : nil
        case .variable(let variable): return (variable.name, .atom)
        case .attributed(let value, let attributes):
            for attribute in attributes {
                if attribute.key == SemanticSymbols.literalSpelling, case .literal(.string(let digits)) = attribute.value {
                    return number(digits)
                }
                guard attribute.key.dictionary == "metadata" else { return nil }
            }
            return print(value)
        case .application(let symbol, let arguments):
            func chain(_ sign: String, _ precedence: Precedence, first: Precedence, rest: Precedence) -> (String, Precedence)? {
                guard arguments.count >= 2, var text = operand(arguments[0], first) else { return nil }
                for argument in arguments.dropFirst() {
                    guard let next = operand(argument, rest) else { return nil }
                    text += sign + next
                }
                return (text, precedence)
            }
            switch symbol {
            case SemanticSymbols.arithmeticAdd: return chain(" + ", .sum, first: .sum, rest: .product)
            case SemanticSymbols.arithmeticSubtract: return chain(" - ", .sum, first: .sum, rest: .product)
            case SemanticSymbols.arithmeticMultiply: return chain("*", .product, first: .product, rest: .power)
            case SemanticSymbols.arithmeticDivide: return chain("/", .product, first: .product, rest: .power)
            case SemanticSymbols.arithmeticPower: return chain("^", .power, first: .atom, rest: .power)
            case SemanticSymbols.arithmeticNegate:
                guard arguments.count == 1, let text = operand(arguments[0], .power) else { return nil }
                return ("-" + text, .negation)
            case SemanticSymbols.arithmeticPositive:
                return arguments.count == 1 ? print(arguments[0]) : nil
            default:
                guard elementary.contains(symbol), let name = GeometryBuiltins.name(of: symbol) else { return nil }
                let texts = arguments.compactMap { print($0)?.text }
                guard texts.count == arguments.count else { return nil }
                return ("\(name)(\(texts.joined(separator: ", ")))", .atom)
            }
        case .literal, .symbol, .binding, .opaque: return nil
        }
    }
}
