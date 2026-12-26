import Foundation

/// How a program's numbers are computed. Every number written in a program, every
/// operation on numbers, and every number that enters a formula passes through here.
///
/// ``Binary64Arithmetic`` is the only implementation. An exact one would keep numbers
/// as formulas and evaluate them last. It needs its own case of ``GeometryValue``,
/// understood by `GeometryEvaluator.scalar`, which reads a number as binary64.
/// `Docs/ManifoldFramework.md` lists what else such a mode requires.
public protocol GeometryArithmetic: Sendable {
    /// `literal` can carry the digits as written, under `SemanticSymbols.literalSpelling`.
    /// Nil if the number cannot be represented.
    func value(ofLiteral literal: SemanticNode) -> GeometryValue?
    func constant(named name: String) -> GeometryValue?
    /// Arithmetic, comparisons and elementary functions. Nil when this is not an
    /// operation on numbers; throws ``GeometryArithmeticError`` when it has no value.
    func apply(_ operation: SymbolID, to operands: [GeometryValue]) throws -> GeometryValue?
    /// The formula a number stands for when a map that uses it is differentiated.
    /// Nil if the value is not a number.
    func formula(of number: GeometryValue) -> SemanticNode?
}

public struct GeometryArithmeticError: Error, Hashable, Sendable {
    public let message: String
    public init(_ message: String) { self.message = message }
}

public struct Binary64Arithmetic: GeometryArithmetic {
    public init() {}

    public func value(ofLiteral literal: SemanticNode) -> GeometryValue? {
        switch literal {
        case .attributed(let value, _): return self.value(ofLiteral: value)
        case .literal(.integer(let digits)): return Double(digits).flatMap { $0.isFinite ? .real($0) : nil }
        case .literal(.real(let number)): return .real(number)
        default: return nil
        }
    }

    public func constant(named name: String) -> GeometryValue? {
        GeometryBuiltins.constant(named: name).map(GeometryValue.real)
    }

    public func formula(of number: GeometryValue) -> SemanticNode? {
        guard case .real(let value) = number else { return nil }
        return value.rounded() == value && abs(value) < 1e15 ? .integer(Int(value)) : .real(value)
    }

    public func apply(_ operation: SymbolID, to operands: [GeometryValue]) throws -> GeometryValue? {
        typealias S = SemanticSymbols
        let x = operands.compactMap { operand -> Double? in
            if case .real(let number) = operand { return number }
            return nil
        }
        guard x.count == operands.count else { return nil }
        let value: Double
        switch (operation, x.count) {
        case (S.relationLess, 2): return .boolean(x[0] < x[1])
        case (S.relationLessEqual, 2): return .boolean(x[0] <= x[1])
        case (S.relationGreater, 2): return .boolean(x[0] > x[1])
        case (S.relationGreaterEqual, 2): return .boolean(x[0] >= x[1])
        case (S.relationEqual, 2): return .boolean(x[0] == x[1])
        case (S.relationNotEqual, 2): return .boolean(x[0] != x[1])
        case (S.arithmeticPositive, 1): value = x[0]
        case (S.arithmeticNegate, 1): value = -x[0]
        case (S.arithmeticAdd, 2): value = x[0] + x[1]
        case (S.arithmeticSubtract, 2): value = x[0] - x[1]
        case (S.arithmeticMultiply, 2): value = x[0] * x[1]
        case (S.arithmeticDivide, 2):
            guard x[1] != 0 else { throw GeometryArithmeticError("Division by zero.") }
            value = x[0] / x[1]
        case (S.arithmeticPower, 2): value = pow(x[0], x[1])
        case (S.elementaryArcTangent2, 2):
            guard x[0] != 0 || x[1] != 0 else { throw GeometryArithmeticError("atan2 is undefined at the origin.") }
            value = atan2(x[0], x[1])
        case (S.elementarySine, 1): value = sin(x[0])
        case (S.elementaryCosine, 1): value = cos(x[0])
        case (S.elementaryTangent, 1): value = tan(x[0])
        case (S.elementaryArcSine, 1): value = asin(x[0])
        case (S.elementaryArcCosine, 1): value = acos(x[0])
        case (S.elementaryArcTangent, 1): value = atan(x[0])
        case (S.elementaryHyperbolicSine, 1): value = sinh(x[0])
        case (S.elementaryHyperbolicCosine, 1): value = cosh(x[0])
        case (S.elementaryHyperbolicTangent, 1): value = tanh(x[0])
        case (S.elementarySquareRoot, 1): value = sqrt(x[0])
        case (S.elementaryExponential, 1): value = exp(x[0])
        case (S.elementaryLogarithm, 1): value = log(x[0])
        case (S.elementaryAbsoluteValue, 1): value = abs(x[0])
        default: return nil
        }
        guard value.isFinite else {
            throw GeometryArithmeticError(GeometryBuiltins.name(of: operation).map {
                "'\($0)' result is outside the finite real domain."
            } ?? "Arithmetic result is not finite and real.")
        }
        return .real(value)
    }
}
