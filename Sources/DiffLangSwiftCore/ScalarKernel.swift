import Foundation

/// Real-valued semantic expressions compiled to a flat instruction list.
///
/// This is an ahead-of-time interpreter in plain Swift: it generates no machine
/// code, so it runs unchanged on visionOS. All outputs share one instruction
/// list, and equal subexpressions are computed once.
///
/// Values follow the reference evaluator: binary64 arithmetic, and an evaluation
/// fails if any intermediate result is not finite, even when the final one is.
///
/// The instruction list is public so another engine can run the same kernel. This
/// evaluator is the reference such an engine must agree with.
public struct ScalarKernel: Hashable, Sendable {
    public enum Function: Hashable, Sendable {
        case negate, sine, cosine, tangent, squareRoot, exponential, logarithm, absoluteValue
    }

    public enum Operation: Hashable, Sendable {
        case add, subtract, multiply, divide, power, arcTangent2
    }

    /// Operands are indices of earlier instructions.
    public enum Instruction: Hashable, Sendable {
        case constant(Double)
        case parameter(Int)
        case unary(Function, Int)
        case binary(Operation, Int, Int)
    }

    public let parameters: [String]
    public let instructions: [Instruction]
    /// The instruction that computes each output.
    public let outputs: [Int]

    public var instructionCount: Int { instructions.count }
    public var outputCount: Int { outputs.count }

    /// Throws `SemanticArchitectureError` for unknown variables and for anything
    /// that is not a real scalar operation, such as an unexpanded user map.
    public init(outputs: [SemanticNode], parameters: [String]) throws {
        var compiler = Compiler(parameters: parameters)
        self.outputs = try outputs.map { try compiler.compile($0) }
        self.parameters = parameters
        instructions = compiler.instructions
    }

    /// Returns nil when the point lies outside the expressions' real domain.
    public func evaluate(_ arguments: [Double]) -> [Double]? {
        var workspace: [Double] = []
        return evaluate(arguments, workspace: &workspace)
    }

    /// Reuse `workspace` across calls to avoid an allocation per point.
    public func evaluate(_ arguments: [Double], workspace: inout [Double]) -> [Double]? {
        precondition(arguments.count == parameters.count, "Kernel argument count mismatch")
        workspace.removeAll(keepingCapacity: true)
        workspace.reserveCapacity(instructions.count)
        for instruction in instructions {
            let value: Double
            switch instruction {
            case .constant(let constant): value = constant
            case .parameter(let index): value = arguments[index]
            case .unary(let function, let operand):
                let x = workspace[operand]
                switch function {
                case .negate: value = -x
                case .sine: value = sin(x)
                case .cosine: value = cos(x)
                case .tangent: value = tan(x)
                case .squareRoot: value = x.squareRoot()
                case .exponential: value = exp(x)
                case .logarithm: value = log(x)
                case .absoluteValue: value = abs(x)
                }
            case .binary(let operation, let left, let right):
                let x = workspace[left], y = workspace[right]
                switch operation {
                case .add: value = x + y
                case .subtract: value = x - y
                case .multiply: value = x * y
                case .divide: value = x / y
                case .power: value = pow(x, y)
                case .arcTangent2: value = x == 0 && y == 0 ? .nan : atan2(x, y)
                }
            }
            guard value.isFinite else { return nil }
            workspace.append(value)
        }
        return outputs.map { workspace[$0] }
    }
}

private struct Compiler {
    let parameters: [String]
    var instructions: [ScalarKernel.Instruction] = []
    private var known: [ScalarKernel.Instruction: Int] = [:]

    init(parameters: [String]) { self.parameters = parameters }

    private static let functions: [SymbolID: ScalarKernel.Function] = [
        SemanticSymbols.arithmeticNegate: .negate,
        SemanticSymbols.elementarySine: .sine,
        SemanticSymbols.elementaryCosine: .cosine,
        SemanticSymbols.elementaryTangent: .tangent,
        SemanticSymbols.elementarySquareRoot: .squareRoot,
        SemanticSymbols.elementaryExponential: .exponential,
        SemanticSymbols.elementaryLogarithm: .logarithm,
        SemanticSymbols.elementaryAbsoluteValue: .absoluteValue
    ]

    private static let operations: [SymbolID: ScalarKernel.Operation] = [
        SemanticSymbols.arithmeticAdd: .add,
        SemanticSymbols.arithmeticSubtract: .subtract,
        SemanticSymbols.arithmeticMultiply: .multiply,
        SemanticSymbols.arithmeticDivide: .divide,
        SemanticSymbols.arithmeticPower: .power,
        SemanticSymbols.elementaryArcTangent2: .arcTangent2
    ]

    /// Functions written with the instructions above, so that engines running this
    /// kernel need nothing new. `sinh` and `tanh` keep full absolute precision, but
    /// lose relative precision near zero.
    private static let expansions: [SymbolID: @Sendable (SemanticNode) -> SemanticNode] = {
        typealias S = SemanticSymbols
        @Sendable func exp(_ x: SemanticNode) -> SemanticNode { .application(S.elementaryExponential, x) }
        @Sendable func minus(_ x: SemanticNode) -> SemanticNode { .application(S.arithmeticNegate, x) }
        @Sendable func half(_ sign: SymbolID, _ x: SemanticNode) -> SemanticNode {
            .application(S.arithmeticDivide, .application(sign, exp(x), exp(minus(x))), .integer(2))
        }
        /// √(1 - x²), factored to stay accurate near ±1.
        @Sendable func complement(_ x: SemanticNode) -> SemanticNode {
            .application(S.elementarySquareRoot, .application(S.arithmeticMultiply,
                .application(S.arithmeticSubtract, .integer(1), x), .application(S.arithmeticAdd, .integer(1), x)))
        }
        return [
            S.elementaryHyperbolicSine: { half(S.arithmeticSubtract, $0) },
            S.elementaryHyperbolicCosine: { half(S.arithmeticAdd, $0) },
            // 1 - 2/(e²ˣ + 1): has no value above x ≈ 354, where e²ˣ overflows.
            S.elementaryHyperbolicTangent: { x in
                .application(S.arithmeticSubtract, .integer(1), .application(S.arithmeticDivide, .integer(2),
                    .application(S.arithmeticAdd, exp(.application(S.arithmeticMultiply, .integer(2), x)), .integer(1))))
            },
            S.elementaryArcSine: { .application(S.elementaryArcTangent2, $0, complement($0)) },
            S.elementaryArcCosine: { .application(S.elementaryArcTangent2, complement($0), $0) },
            S.elementaryArcTangent: { .application(S.elementaryArcTangent2, $0, .integer(1)) }
        ]
    }()

    private static let variadic: Set<SymbolID> = [
        SemanticSymbols.arithmeticAdd, SemanticSymbols.arithmeticMultiply
    ]

    private mutating func emit(_ instruction: ScalarKernel.Instruction) -> Int {
        if let index = known[instruction] { return index }
        instructions.append(instruction)
        known[instruction] = instructions.count - 1
        return instructions.count - 1
    }

    mutating func compile(_ node: SemanticNode) throws -> Int {
        switch node {
        case .literal(.real(let value)):
            return emit(.constant(value))
        case .literal(.integer(let digits)):
            guard let value = Double(digits), value.isFinite else { throw unsupported("the literal \(digits)") }
            return emit(.constant(value))
        case .variable(let variable):
            if let index = parameters.firstIndex(of: variable.name) { return emit(.parameter(index)) }
            if let constant = GeometryBuiltins.constant(named: variable.name) { return emit(.constant(constant)) }
            throw SemanticArchitectureError.unknownVariable(variable.name)
        case .attributed(let value, let attributes):
            // Literal spelling is provenance; a named argument would change meaning.
            guard attributes.allSatisfy({ $0.key.dictionary == "metadata" }) else {
                throw unsupported("a named argument")
            }
            return try compile(value)
        case .application(let symbol, let arguments):
            return try compile(symbol, arguments)
        case .literal, .symbol, .binding, .opaque:
            throw unsupported("a non-numeric expression")
        }
    }

    private mutating func compile(_ symbol: SymbolID, _ arguments: [SemanticNode]) throws -> Int {
        if symbol == SemanticSymbols.arithmeticPositive {
            try require(.exact(1), symbol, arguments)
            return try compile(arguments[0])
        }
        if let function = Self.functions[symbol] {
            try require(.exact(1), symbol, arguments)
            return emit(.unary(function, try compile(arguments[0])))
        }
        if let expansion = Self.expansions[symbol] {
            try require(.exact(1), symbol, arguments)
            return try compile(expansion(arguments[0]))
        }
        guard let operation = Self.operations[symbol] else {
            throw SemanticArchitectureError.unhandledOperator(pass: "scalar kernel", symbol: symbol)
        }
        try require(Self.variadic.contains(symbol) ? .minimum(2) : .exact(2), symbol, arguments)
        var result = try compile(arguments[0])
        for argument in arguments.dropFirst() {
            result = emit(.binary(operation, result, try compile(argument)))
        }
        return result
    }

    private func require(_ arity: OperatorArity, _ symbol: SymbolID, _ arguments: [SemanticNode]) throws {
        guard arity.accepts(arguments.count) else {
            throw SemanticArchitectureError.invalidArity(symbol: symbol, expected: arity, actual: arguments.count)
        }
    }

    private func unsupported(_ description: String) -> SemanticArchitectureError {
        .unsupportedNode(pass: "scalar kernel", description: description)
    }
}
