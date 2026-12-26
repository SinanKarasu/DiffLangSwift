import Foundation

/// Precision carried by an approximate real scalar.
///
/// This is semantic precision, not a promise about the storage selected by an
/// eventual execution backend.
public enum FloatingPointPrecision: String, Hashable, Codable, Sendable {
    case binary32
    case binary64
    case unspecified
}

/// Scalar domains understood by the first semantic type-checking pass.
public enum ScalarDomain: Hashable, Codable, Sendable {
    case boolean
    case integer
    case real(precision: FloatingPointPrecision)
    case string

    public var isReal: Bool {
        if case .real = self {
            return true
        }
        return false
    }
}

/// A tensor dimension may be concrete or retain a symbolic name.
///
/// Symbolic dimensions compare by name. Constraint solving for unknown and
/// inferred dimensions is intentionally deferred until a later type-checking
/// phase needs it.
public enum TensorDimension: Hashable, Codable, Sendable {
    case fixed(Int)
    case symbolic(String)

    public static func validatedFixed(_ value: Int) throws -> Self {
        guard value >= 0 else {
            throw SemanticTypeError.invalidDimension(value)
        }
        return .fixed(value)
    }
}

/// Backend-neutral mathematical types.
///
/// A tensor type describes mathematical element and shape information. It does
/// not select a MultilinearMath storage layout, an Accelerate data type, or a
/// device.
public indirect enum SemanticType: Hashable, Codable, Sendable {
    case scalar(ScalarDomain)
    case tensor(element: ScalarDomain, shape: [TensorDimension])
    case manifold(ManifoldType)
    case point(manifold: String)
    case geometricTensor(GeometricTensorType)
    case linearMap(domain: SemanticType, codomain: SemanticType)
    case function(parameters: [SemanticType], result: SemanticType)

    public static let boolean = Self.scalar(.boolean)
    public static let integer = Self.scalar(.integer)
    public static let real = Self.scalar(.real(precision: .unspecified))
    public static let float32 = Self.scalar(.real(precision: .binary32))
    public static let float64 = Self.scalar(.real(precision: .binary64))

    public var scalarDomain: ScalarDomain? {
        switch self {
        case .scalar(let domain):
            return domain
        case .tensor(let element, _):
            return element
        case .geometricTensor(let tensor):
            return tensor.scalar
        case .manifold, .point, .linearMap, .function:
            return nil
        }
    }

    public var isRealValued: Bool {
        scalarDomain?.isReal == true
    }
}

extension SemanticType: CustomStringConvertible {
    public var description: String {
        switch self {
        case .scalar(let domain):
            return domain.description
        case .tensor(let element, let shape):
            let renderedShape = shape.map(\.description).joined(separator: ", ")
            return "Tensor<\(element), [\(renderedShape)]>"
        case .manifold(let manifold):
            return "Manifold<\(manifold.name), dim: \(manifold.dimension)>"
        case .point(let manifold):
            return "Point<\(manifold)>"
        case .geometricTensor(let tensor):
            return tensor.description
        case .linearMap(let domain, let codomain):
            return "LinearMap<\(domain), \(codomain)>"
        case .function(let parameters, let result):
            let renderedParameters = parameters.map(\.description).joined(separator: ", ")
            return "(\(renderedParameters)) -> \(result)"
        }
    }
}

public extension SemanticType {
    static func tangentVector(
        on manifold: String,
        dimension: TensorDimension,
        at point: String
    ) -> Self {
        .geometricTensor(
            GeometricTensorType(
                manifold: manifold,
                dimension: dimension,
                location: .atPoint(point),
                variance: [.contravariant]
            )
        )
    }

    static func cotangentVector(
        on manifold: String,
        dimension: TensorDimension,
        at point: String
    ) -> Self {
        .geometricTensor(
            GeometricTensorType(
                manifold: manifold,
                dimension: dimension,
                location: .atPoint(point),
                variance: [.covariant]
            )
        )
    }

    static func tensorField(
        on manifold: String,
        dimension: TensorDimension,
        contravariant: Int,
        covariant: Int,
        symmetry: TensorSymmetry = .none
    ) -> Self {
        .geometricTensor(
            GeometricTensorType(
                manifold: manifold,
                dimension: dimension,
                location: .field,
                variance: Array(repeating: .contravariant, count: contravariant)
                    + Array(repeating: .covariant, count: covariant),
                symmetry: symmetry
            )
        )
    }

    static func metricField(
        on manifold: String,
        dimension: TensorDimension
    ) -> Self {
        tensorField(
            on: manifold,
            dimension: dimension,
            contravariant: 0,
            covariant: 2,
            symmetry: .metric
        )
    }
}

extension ScalarDomain: CustomStringConvertible {
    public var description: String {
        switch self {
        case .boolean:
            return "Bool"
        case .integer:
            return "Integer"
        case .real(.binary32):
            return "Float32"
        case .real(.binary64):
            return "Float64"
        case .real(.unspecified):
            return "Real"
        case .string:
            return "String"
        }
    }
}

extension TensorDimension: CustomStringConvertible {
    public var description: String {
        switch self {
        case .fixed(let value):
            return String(value)
        case .symbolic(let name):
            return name
        }
    }
}

/// Types supplied by declarations or the surrounding document environment.
public struct SemanticTypeEnvironment: Hashable, Codable, Sendable {
    public var variables: [String: SemanticType]

    public init(variables: [String: SemanticType] = [:]) {
        self.variables = variables
    }

    public subscript(_ name: String) -> SemanticType? {
        get { variables[name] }
        set { variables[name] = newValue }
    }
}

public enum SemanticTypeError: Error, Equatable, Sendable {
    case invalidDimension(Int)
    case unknownVariable(String)
    case unsupportedNode(String)
    case unsupportedOperator(SymbolID)
    case invalidArity(symbol: SymbolID, expected: OperatorArity, actual: Int)
    case incompatibleOperands(symbol: SymbolID, left: SemanticType, right: SemanticType)
    case expectedTensor(symbol: SymbolID, actual: SemanticType)
    case expectedRealValue(symbol: SymbolID, actual: SemanticType)
    case expectedBoolean(symbol: SymbolID, actual: SemanticType)
    case expectedRealScalarObjective(actual: SemanticType)
    case expectedVariable(symbol: SymbolID)
    case incompatibleContraction(left: [TensorDimension], right: [TensorDimension])
    case unsupportedTensorRanks(left: Int, right: Int)
    case exponentMustBeInteger
    case malformedDenseTensor(String)
    case expectedGeometricTensor(symbol: SymbolID, actual: SemanticType)
    case expectedMetric(symbol: SymbolID, actual: SemanticType)
    case incompatibleGeometricContexts(left: GeometricTensorType, right: GeometricTensorType)
    case invalidTensorSlot(slot: Int, rank: Int)
    case cannotContractSameVariance(left: Variance, right: Variance)
    case expectedPoint(symbol: SymbolID, actual: SemanticType)
    case expectedSmoothScalarFunction(symbol: SymbolID, actual: SemanticType)
}

extension SemanticTypeError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .invalidDimension(let value):
            return "Tensor dimensions cannot be negative; received \(value)."
        case .unknownVariable(let name):
            return "No semantic type is known for variable \(name)."
        case .unsupportedNode(let description):
            return "The semantic type checker does not support \(description)."
        case .unsupportedOperator(let symbol):
            return "The semantic type checker has no rule for \(symbol)."
        case .invalidArity(let symbol, let expected, let actual):
            return "\(symbol) received \(actual) argument(s); expected \(expected)."
        case .incompatibleOperands(let symbol, let left, let right):
            return "\(symbol) cannot combine \(left) and \(right)."
        case .expectedTensor(let symbol, let actual):
            return "\(symbol) requires a tensor, but received \(actual)."
        case .expectedRealValue(let symbol, let actual):
            return "\(symbol) requires a real scalar or tensor, but received \(actual)."
        case .expectedBoolean(let symbol, let actual):
            return "\(symbol) requires a Boolean, but received \(actual)."
        case .expectedRealScalarObjective(let actual):
            return "A gradient objective must be a real scalar, but received \(actual)."
        case .expectedVariable(let symbol):
            return "\(symbol) requires its first argument to identify a variable."
        case .incompatibleContraction(let left, let right):
            return "Tensor contraction dimensions do not match: \(left) and \(right)."
        case .unsupportedTensorRanks(let left, let right):
            return "Tensor multiplication does not yet support ranks \(left) and \(right)."
        case .exponentMustBeInteger:
            return "The first type-checking phase requires an integer exponent."
        case .malformedDenseTensor(let message):
            return "Malformed dense tensor: \(message)"
        case .expectedGeometricTensor(let symbol, let actual):
            return "\(symbol) requires a geometric tensor, but received \(actual)."
        case .expectedMetric(let symbol, let actual):
            return "\(symbol) requires a metric tensor, but received \(actual)."
        case .incompatibleGeometricContexts(let left, let right):
            return "Geometric tensors have incompatible contexts: \(left) and \(right)."
        case .invalidTensorSlot(let slot, let rank):
            return "Tensor slot \(slot) is outside rank \(rank)."
        case .cannotContractSameVariance(let left, let right):
            return "Contraction requires opposite variance, but received \(left.rawValue) and \(right.rawValue)."
        case .expectedPoint(let symbol, let actual):
            return "\(symbol) requires a point, but received \(actual)."
        case .expectedSmoothScalarFunction(let symbol, let actual):
            return "\(symbol) requires a smooth scalar-valued function on a manifold, but received \(actual)."
        }
    }
}

/// Minimal type checker for the first tensor-gradient vertical slice.
///
/// This intentionally supports a small vocabulary. Unknown operators fail with
/// an explicit error instead of acquiring an accidental meaning from a backend.
public struct SemanticTypeChecker: Sendable {
    public var environment: SemanticTypeEnvironment

    public init(environment: SemanticTypeEnvironment = .init()) {
        self.environment = environment
    }

    public func type(of node: SemanticNode) throws -> SemanticType {
        switch node {
        case .literal(let literal):
            return type(of: literal)

        case .variable(let variable):
            guard let type = environment[variable.name] else {
                throw SemanticTypeError.unknownVariable(variable.name)
            }
            return type

        case .symbol(let symbol):
            throw SemanticTypeError.unsupportedNode("bare symbol \(symbol)")

        case .application(let symbol, let arguments):
            return try type(ofApplication: symbol, arguments: arguments)

        case .binding(let binder, _, _):
            throw SemanticTypeError.unsupportedNode("binding \(binder)")

        case .attributed(let value, _):
            return try type(of: value)

        case .opaque(let opaque):
            throw SemanticTypeError.unsupportedNode("opaque node \(opaque.kind)")
        }
    }

    private func type(of literal: SemanticLiteral) -> SemanticType {
        switch literal {
        case .boolean:
            return .boolean
        case .integer:
            return .integer
        case .real:
            return .float64
        case .string:
            return .scalar(.string)
        }
    }

    private func type(
        ofApplication symbol: SymbolID,
        arguments: [SemanticNode]
    ) throws -> SemanticType {
        switch symbol {
        case SemanticSymbols.arithmeticAdd,
             SemanticSymbols.arithmeticSubtract,
             SemanticSymbols.arithmeticMultiply,
             SemanticSymbols.arithmeticDivide,
             SemanticSymbols.arithmeticRemainder:
            return try typeOfPointwiseApplication(symbol, arguments: arguments)

        case SemanticSymbols.arithmeticPower:
            return try typeOfPower(arguments)

        case SemanticSymbols.arithmeticNegate:
            return try typeOfUnaryNumeric(symbol, arguments: arguments)

        case SemanticSymbols.relationEqual,
             SemanticSymbols.relationNotEqual,
             SemanticSymbols.relationLess,
             SemanticSymbols.relationLessEqual,
             SemanticSymbols.relationGreater,
             SemanticSymbols.relationGreaterEqual:
            return try typeOfRelation(symbol, arguments: arguments)

        case SemanticSymbols.logicAnd,
             SemanticSymbols.logicOr,
             SemanticSymbols.logicXor:
            return try typeOfLogic(symbol, arguments: arguments, arity: .exact(2))

        case SemanticSymbols.logicNot:
            return try typeOfLogic(symbol, arguments: arguments, arity: .exact(1))

        case SemanticSymbols.elementarySquareRoot,
             SemanticSymbols.elementaryLogarithm:
            return try typeOfRealAnalyticUnary(symbol, arguments: arguments)

        case SemanticSymbols.elementaryAbsoluteValue:
            return try typeOfUnaryNumeric(symbol, arguments: arguments)

        case SemanticSymbols.denseTensor:
            return try typeOfDenseTensor(arguments)

        case SemanticSymbols.tensorMultiply:
            return try typeOfTensorMultiply(arguments)

        case SemanticSymbols.reductionMean:
            return try typeOfMean(arguments)

        case SemanticSymbols.calculusGradient:
            return try typeOfGradient(arguments)

        case SemanticSymbols.geometryTensorProduct:
            return try typeOfGeometricTensorProduct(arguments)

        case SemanticSymbols.geometryContraction:
            return try typeOfGeometricContraction(arguments)

        case SemanticSymbols.geometryPairing:
            return try typeOfGeometricPairing(arguments)

        case SemanticSymbols.geometryFlat:
            return try typeOfFlat(arguments)

        case SemanticSymbols.geometrySharp:
            return try typeOfSharp(arguments)

        case SemanticSymbols.geometryDifferential:
            return try typeOfDifferential(arguments)

        case SemanticSymbols.geometryGradient:
            return try typeOfGeometricGradient(arguments)

        default:
            throw SemanticTypeError.unsupportedOperator(symbol)
        }
    }

    private func typeOfPointwiseApplication(
        _ symbol: SymbolID,
        arguments: [SemanticNode]
    ) throws -> SemanticType {
        let expectedArity: OperatorArity = [
            SemanticSymbols.arithmeticSubtract,
            SemanticSymbols.arithmeticDivide,
            SemanticSymbols.arithmeticRemainder
        ].contains(symbol) ? .exact(2) : .minimum(2)
        guard expectedArity.accepts(arguments.count) else {
            throw SemanticTypeError.invalidArity(
                symbol: symbol,
                expected: expectedArity,
                actual: arguments.count
            )
        }

        let types = try arguments.map(type(of:))
        guard let first = types.first else {
            throw SemanticTypeError.invalidArity(
                symbol: symbol,
                expected: expectedArity,
                actual: 0
            )
        }

        if types.contains(where: { type in
            if case .geometricTensor = type { return true }
            return false
        }) {
            return try typeOfGeometricArithmetic(symbol, types: types)
        }

        for next in types.dropFirst() where next != first {
            throw SemanticTypeError.incompatibleOperands(
                symbol: symbol,
                left: first,
                right: next
            )
        }
        guard first.isRealValued || first == .integer else {
            throw SemanticTypeError.expectedRealValue(symbol: symbol, actual: first)
        }
        return first
    }

    private func typeOfGeometricArithmetic(
        _ symbol: SymbolID,
        types: [SemanticType]
    ) throws -> SemanticType {
        if symbol == SemanticSymbols.arithmeticAdd
            || symbol == SemanticSymbols.arithmeticSubtract,
           let first = types.first,
           case .geometricTensor = first,
           types.dropFirst().allSatisfy({ $0 == first }) {
            return first
        }
        if symbol == SemanticSymbols.arithmeticMultiply,
           types.count == 2,
           let geometric = scalarTimesGeometric(types[0], types[1]) {
            return geometric
        }
        if symbol == SemanticSymbols.arithmeticDivide,
           types.count == 2,
           case .geometricTensor = types[0],
           isRealScalar(types[1]) {
            return types[0]
        }
        throw SemanticTypeError.incompatibleOperands(
            symbol: symbol,
            left: types[0],
            right: types.count > 1 ? types[1] : types[0]
        )
    }

    private func scalarTimesGeometric(
        _ left: SemanticType,
        _ right: SemanticType
    ) -> SemanticType? {
        if case .scalar(let scalar) = left,
           scalar.isReal || scalar == .integer,
           case .geometricTensor(let tensor) = right {
            return .geometricTensor(tensor)
        }
        if case .geometricTensor(let tensor) = left,
           case .scalar(let scalar) = right,
           scalar.isReal || scalar == .integer {
            return .geometricTensor(tensor)
        }
        return nil
    }

    private func isRealScalar(_ type: SemanticType) -> Bool {
        guard case .scalar(let scalar) = type else { return false }
        return scalar.isReal || scalar == .integer
    }

    private func typeOfUnaryNumeric(
        _ symbol: SymbolID,
        arguments: [SemanticNode]
    ) throws -> SemanticType {
        try requireArity(.exact(1), symbol: symbol, arguments: arguments)
        let value = try type(of: arguments[0])
        guard value.isRealValued || value == .integer else {
            throw SemanticTypeError.expectedRealValue(symbol: symbol, actual: value)
        }
        return value
    }

    private func typeOfRealAnalyticUnary(
        _ symbol: SymbolID,
        arguments: [SemanticNode]
    ) throws -> SemanticType {
        let value = try typeOfUnaryNumeric(symbol, arguments: arguments)
        return value == .integer ? .real : value
    }

    private func typeOfRelation(
        _ symbol: SymbolID,
        arguments: [SemanticNode]
    ) throws -> SemanticType {
        try requireArity(.exact(2), symbol: symbol, arguments: arguments)
        let left = try type(of: arguments[0])
        let right = try type(of: arguments[1])
        guard left == right else {
            throw SemanticTypeError.incompatibleOperands(
                symbol: symbol,
                left: left,
                right: right
            )
        }
        return .boolean
    }

    private func typeOfLogic(
        _ symbol: SymbolID,
        arguments: [SemanticNode],
        arity: OperatorArity
    ) throws -> SemanticType {
        try requireArity(arity, symbol: symbol, arguments: arguments)
        for argument in arguments {
            let value = try type(of: argument)
            guard value == .boolean else {
                throw SemanticTypeError.expectedBoolean(symbol: symbol, actual: value)
            }
        }
        return .boolean
    }

    private func typeOfDenseTensor(_ arguments: [SemanticNode]) throws -> SemanticType {
        try requireArity(
            .exact(2),
            symbol: SemanticSymbols.denseTensor,
            arguments: arguments
        )
        guard case .application(let shapeSymbol, let dimensions) = arguments[0],
              shapeSymbol == SemanticSymbols.list,
              case .application(let elementSymbol, let elements) = arguments[1],
              elementSymbol == SemanticSymbols.list else {
            throw SemanticTypeError.malformedDenseTensor("expected shape and element lists")
        }
        let shape = try dimensions.map { dimension -> TensorDimension in
            guard case .literal(.integer(let text)) = dimension,
                  let value = Int(text), value >= 0 else {
                throw SemanticTypeError.malformedDenseTensor(
                    "dimensions must be nonnegative integers"
                )
            }
            return .fixed(value)
        }
        guard elements.allSatisfy({ node in
            if case .literal(.real) = node { return true }
            if case .literal(.integer) = node { return true }
            return false
        }) else {
            throw SemanticTypeError.malformedDenseTensor("elements must be real numbers")
        }
        let expectedCount = try shape.reduce(1) { count, dimension in
            guard case .fixed(let value) = dimension else { return count }
            let (product, overflow) = count.multipliedReportingOverflow(by: value)
            guard !overflow else {
                throw SemanticTypeError.malformedDenseTensor("shape is too large")
            }
            return product
        }
        guard expectedCount == elements.count else {
            throw SemanticTypeError.malformedDenseTensor(
                "shape requires \(expectedCount) elements; received \(elements.count)"
            )
        }
        return .tensor(element: .real(precision: .binary64), shape: shape)
    }

    private func typeOfPower(_ arguments: [SemanticNode]) throws -> SemanticType {
        try requireArity(.exact(2), symbol: SemanticSymbols.arithmeticPower, arguments: arguments)
        let base = try type(of: arguments[0])
        guard base.isRealValued || base == .integer else {
            throw SemanticTypeError.expectedRealValue(
                symbol: SemanticSymbols.arithmeticPower,
                actual: base
            )
        }
        guard case .literal(.integer) = arguments[1] else {
            throw SemanticTypeError.exponentMustBeInteger
        }
        return base
    }

    private func typeOfTensorMultiply(_ arguments: [SemanticNode]) throws -> SemanticType {
        try requireArity(.exact(2), symbol: SemanticSymbols.tensorMultiply, arguments: arguments)
        let left = try type(of: arguments[0])
        let right = try type(of: arguments[1])

        guard case .tensor(let leftElement, let leftShape) = left else {
            throw SemanticTypeError.expectedTensor(
                symbol: SemanticSymbols.tensorMultiply,
                actual: left
            )
        }
        guard case .tensor(let rightElement, let rightShape) = right else {
            throw SemanticTypeError.expectedTensor(
                symbol: SemanticSymbols.tensorMultiply,
                actual: right
            )
        }
        guard leftElement == rightElement else {
            throw SemanticTypeError.incompatibleOperands(
                symbol: SemanticSymbols.tensorMultiply,
                left: left,
                right: right
            )
        }

        switch (leftShape.count, rightShape.count) {
        case (2, 1):
            guard leftShape[1] == rightShape[0] else {
                throw SemanticTypeError.incompatibleContraction(
                    left: leftShape,
                    right: rightShape
                )
            }
            return .tensor(element: leftElement, shape: [leftShape[0]])

        case (2, 2):
            guard leftShape[1] == rightShape[0] else {
                throw SemanticTypeError.incompatibleContraction(
                    left: leftShape,
                    right: rightShape
                )
            }
            return .tensor(
                element: leftElement,
                shape: [leftShape[0], rightShape[1]]
            )

        default:
            throw SemanticTypeError.unsupportedTensorRanks(
                left: leftShape.count,
                right: rightShape.count
            )
        }
    }

    private func typeOfMean(_ arguments: [SemanticNode]) throws -> SemanticType {
        try requireArity(.exact(1), symbol: SemanticSymbols.reductionMean, arguments: arguments)
        let value = try type(of: arguments[0])
        guard case .tensor(let element, _) = value else {
            throw SemanticTypeError.expectedTensor(
                symbol: SemanticSymbols.reductionMean,
                actual: value
            )
        }
        guard element.isReal else {
            throw SemanticTypeError.expectedRealValue(
                symbol: SemanticSymbols.reductionMean,
                actual: value
            )
        }
        return .scalar(element)
    }

    private func typeOfGradient(_ arguments: [SemanticNode]) throws -> SemanticType {
        try requireArity(.exact(2), symbol: SemanticSymbols.calculusGradient, arguments: arguments)
        guard case .variable(let variable) = arguments[0] else {
            throw SemanticTypeError.expectedVariable(symbol: SemanticSymbols.calculusGradient)
        }
        guard let variableType = environment[variable.name] else {
            throw SemanticTypeError.unknownVariable(variable.name)
        }
        guard variableType.isRealValued else {
            throw SemanticTypeError.expectedRealValue(
                symbol: SemanticSymbols.calculusGradient,
                actual: variableType
            )
        }

        let objectiveType = try type(of: arguments[1])
        guard case .scalar(let objectiveDomain) = objectiveType,
              objectiveDomain.isReal else {
            throw SemanticTypeError.expectedRealScalarObjective(actual: objectiveType)
        }
        return variableType
    }

    private func typeOfGeometricTensorProduct(
        _ arguments: [SemanticNode]
    ) throws -> SemanticType {
        let symbol = SemanticSymbols.geometryTensorProduct
        try requireArity(.exact(2), symbol: symbol, arguments: arguments)
        let left = try requireGeometricTensor(type(of: arguments[0]), symbol: symbol)
        let right = try requireGeometricTensor(type(of: arguments[1]), symbol: symbol)
        try requireCompatibleContext(left, right)
        return .geometricTensor(
            left.replacing(variance: left.variance + right.variance)
        )
    }

    private func typeOfGeometricContraction(
        _ arguments: [SemanticNode]
    ) throws -> SemanticType {
        let symbol = SemanticSymbols.geometryContraction
        try requireArity(.exact(3), symbol: symbol, arguments: arguments)
        let tensor = try requireGeometricTensor(type(of: arguments[0]), symbol: symbol)
        let first = try tensorSlot(arguments[1], rank: tensor.rank)
        let second = try tensorSlot(arguments[2], rank: tensor.rank)
        guard first != second else {
            throw SemanticTypeError.invalidTensorSlot(slot: second, rank: tensor.rank)
        }
        let leftVariance = tensor.variance[first]
        let rightVariance = tensor.variance[second]
        guard leftVariance != rightVariance else {
            throw SemanticTypeError.cannotContractSameVariance(
                left: leftVariance,
                right: rightVariance
            )
        }
        let removed = Set([first, second])
        let remaining = tensor.variance.enumerated().compactMap { index, variance in
            removed.contains(index) ? nil : variance
        }
        return .geometricTensor(tensor.replacing(variance: remaining))
    }

    private func typeOfGeometricPairing(
        _ arguments: [SemanticNode]
    ) throws -> SemanticType {
        let symbol = SemanticSymbols.geometryPairing
        try requireArity(.exact(2), symbol: symbol, arguments: arguments)
        let covector = try requireGeometricTensor(type(of: arguments[0]), symbol: symbol)
        let vector = try requireGeometricTensor(type(of: arguments[1]), symbol: symbol)
        try requireCompatibleContext(covector, vector)
        guard covector.variance == [.covariant], vector.variance == [.contravariant] else {
            throw SemanticTypeError.incompatibleOperands(
                symbol: symbol,
                left: .geometricTensor(covector),
                right: .geometricTensor(vector)
            )
        }
        return .geometricTensor(covector.replacing(variance: []))
    }

    private func typeOfFlat(_ arguments: [SemanticNode]) throws -> SemanticType {
        let symbol = SemanticSymbols.geometryFlat
        try requireArity(.exact(2), symbol: symbol, arguments: arguments)
        let metric = try requireMetric(type(of: arguments[0]), symbol: symbol)
        let vector = try requireGeometricTensor(type(of: arguments[1]), symbol: symbol)
        try requireMetricCompatibility(metric, with: vector)
        guard vector.variance == [.contravariant] else {
            throw SemanticTypeError.incompatibleOperands(
                symbol: symbol,
                left: .geometricTensor(metric),
                right: .geometricTensor(vector)
            )
        }
        return .geometricTensor(vector.replacing(variance: [.covariant]))
    }

    private func typeOfSharp(_ arguments: [SemanticNode]) throws -> SemanticType {
        let symbol = SemanticSymbols.geometrySharp
        try requireArity(.exact(2), symbol: symbol, arguments: arguments)
        let metric = try requireMetric(type(of: arguments[0]), symbol: symbol)
        let covector = try requireGeometricTensor(type(of: arguments[1]), symbol: symbol)
        try requireMetricCompatibility(metric, with: covector)
        guard covector.variance == [.covariant] else {
            throw SemanticTypeError.incompatibleOperands(
                symbol: symbol,
                left: .geometricTensor(metric),
                right: .geometricTensor(covector)
            )
        }
        return .geometricTensor(covector.replacing(variance: [.contravariant]))
    }

    private func typeOfDifferential(
        _ arguments: [SemanticNode]
    ) throws -> SemanticType {
        let symbol = SemanticSymbols.geometryDifferential
        try requireArity(.exact(2), symbol: symbol, arguments: arguments)
        let functionType = try type(of: arguments[0])
        guard case .function(let parameters, let result) = functionType,
              parameters.count == 1,
              case .point(let manifold) = parameters[0],
              case .scalar(let resultDomain) = result,
              resultDomain.isReal else {
            throw SemanticTypeError.expectedSmoothScalarFunction(
                symbol: symbol,
                actual: functionType
            )
        }
        let pointType = try type(of: arguments[1])
        guard pointType == .point(manifold: manifold) else {
            throw SemanticTypeError.expectedPoint(symbol: symbol, actual: pointType)
        }
        guard case .variable(let point) = arguments[1] else {
            throw SemanticTypeError.expectedVariable(symbol: symbol)
        }
        return .geometricTensor(
            GeometricTensorType(
                manifold: manifold,
                dimension: dimension(of: manifold),
                location: .atPoint(point.name),
                variance: [.covariant]
            )
        )
    }

    private func typeOfGeometricGradient(
        _ arguments: [SemanticNode]
    ) throws -> SemanticType {
        let symbol = SemanticSymbols.geometryGradient
        try requireArity(.exact(3), symbol: symbol, arguments: arguments)
        let differential = try typeOfDifferential([arguments[1], arguments[2]])
        let covector = try requireGeometricTensor(differential, symbol: symbol)
        let metric = try requireMetric(type(of: arguments[0]), symbol: symbol)
        try requireMetricCompatibility(metric, with: covector)
        return .geometricTensor(
            covector.replacing(variance: [.contravariant])
        )
    }

    private func requireGeometricTensor(
        _ type: SemanticType,
        symbol: SymbolID
    ) throws -> GeometricTensorType {
        guard case .geometricTensor(let tensor) = type else {
            throw SemanticTypeError.expectedGeometricTensor(symbol: symbol, actual: type)
        }
        return tensor
    }

    private func requireMetric(
        _ type: SemanticType,
        symbol: SymbolID
    ) throws -> GeometricTensorType {
        let tensor = try requireGeometricTensor(type, symbol: symbol)
        guard tensor.symmetry == .metric,
              tensor.variance == [.covariant, .covariant] else {
            throw SemanticTypeError.expectedMetric(symbol: symbol, actual: type)
        }
        return tensor
    }

    private func requireCompatibleContext(
        _ left: GeometricTensorType,
        _ right: GeometricTensorType
    ) throws {
        guard left.manifold == right.manifold,
              left.dimension == right.dimension,
              left.location == right.location,
              left.scalar == right.scalar else {
            throw SemanticTypeError.incompatibleGeometricContexts(
                left: left,
                right: right
            )
        }
    }

    private func requireMetricCompatibility(
        _ metric: GeometricTensorType,
        with tensor: GeometricTensorType
    ) throws {
        let locationMatches = metric.location == .field || metric.location == tensor.location
        guard metric.manifold == tensor.manifold,
              metric.dimension == tensor.dimension,
              metric.scalar == tensor.scalar,
              locationMatches else {
            throw SemanticTypeError.incompatibleGeometricContexts(
                left: metric,
                right: tensor
            )
        }
    }

    private func tensorSlot(_ node: SemanticNode, rank: Int) throws -> Int {
        guard case .literal(.integer(let text)) = node,
              let value = Int(text),
              (0 ..< rank).contains(value) else {
            let value: Int
            if case .literal(.integer(let text)) = node {
                value = Int(text) ?? -1
            } else {
                value = -1
            }
            throw SemanticTypeError.invalidTensorSlot(slot: value, rank: rank)
        }
        return value
    }

    private func dimension(of manifold: String) -> TensorDimension {
        guard case .manifold(let declaration) = environment[manifold] else {
            return .symbolic("dim(\(manifold))")
        }
        return declaration.dimension
    }

    private func requireArity(
        _ expected: OperatorArity,
        symbol: SymbolID,
        arguments: [SemanticNode]
    ) throws {
        guard expected.accepts(arguments.count) else {
            throw SemanticTypeError.invalidArity(
                symbol: symbol,
                expected: expected,
                actual: arguments.count
            )
        }
    }
}
