import Foundation

/// A stable, serialization-independent identity for a semantic symbol.
///
/// This mirrors the useful part of OpenMath symbol identity without requiring
/// any particular wire format.
public struct SymbolID: Hashable, Codable, Sendable, CustomStringConvertible {
    public var base: String
    public var dictionary: String
    public var name: String
    public var version: Int?

    public init(
        base: String = "https://difflang.dev/cd",
        dictionary: String,
        name: String,
        version: Int? = nil
    ) {
        self.base = base
        self.dictionary = dictionary
        self.name = name
        self.version = version
    }

    public var description: String {
        let qualifiedName = "\(dictionary).\(name)"
        guard let version else {
            return qualifiedName
        }
        return "\(qualifiedName)@\(version)"
    }
}

public struct SemanticVariable: Hashable, Codable, Sendable {
    public var name: String

    public init(_ name: String) {
        self.name = name
    }
}

public enum SemanticLiteral: Hashable, Codable, Sendable {
    case boolean(Bool)
    case integer(String)
    case real(Double)
    case string(String)
}

public struct SemanticAttribute: Hashable, Codable, Sendable {
    public var key: SymbolID
    public var value: SemanticNode

    public init(key: SymbolID, value: SemanticNode) {
        self.key = key
        self.value = value
    }
}

public struct OpaqueSemanticNode: Hashable, Codable, Sendable {
    public var kind: String
    public var payload: String

    public init(kind: String, payload: String) {
        self.kind = kind
        self.payload = payload
    }
}

/// The deliberately small, closed structural kernel of the semantic tree.
///
/// New mathematical operations should normally be applications of new
/// ``SymbolID`` values, not new enum cases.
public indirect enum SemanticNode: Hashable, Codable, Sendable {
    case literal(SemanticLiteral)
    case variable(SemanticVariable)
    case symbol(SymbolID)
    case application(operator: SymbolID, arguments: [SemanticNode])
    case binding(binder: SymbolID, variables: [SemanticVariable], body: SemanticNode)
    case attributed(SemanticNode, attributes: [SemanticAttribute])
    case opaque(OpaqueSemanticNode)
}

public extension SemanticNode {
    static func variable(_ name: String) -> Self {
        .variable(SemanticVariable(name))
    }

    static func string(_ value: String) -> Self {
        .literal(.string(value))
    }

    static func real(_ value: Double) -> Self {
        .literal(.real(value))
    }

    static func integer(_ value: Int) -> Self {
        .literal(.integer(String(value)))
    }

    static func application(_ symbol: SymbolID, _ arguments: SemanticNode...) -> Self {
        .application(operator: symbol, arguments: arguments)
    }
}

/// Shared symbol identities used by the provisional bridge and example passes.
public enum SemanticSymbols {
    public static let arithmeticAdd = SymbolID(dictionary: "arithmetic", name: "add")
    public static let arithmeticMultiply = SymbolID(dictionary: "arithmetic", name: "multiply")
    public static let arithmeticSubtract = SymbolID(
        dictionary: "arithmetic",
        name: "subtract",
        version: 1
    )
    public static let arithmeticPower = SymbolID(
        dictionary: "arithmetic",
        name: "power",
        version: 1
    )
    public static let arithmeticDivide = SymbolID(
        dictionary: "arithmetic",
        name: "divide",
        version: 1
    )
    public static let arithmeticRemainder = SymbolID(
        dictionary: "arithmetic",
        name: "remainder",
        version: 1
    )
    public static let arithmeticNegate = SymbolID(
        dictionary: "arithmetic",
        name: "negate",
        version: 1
    )
    public static let arithmeticPositive = SymbolID(
        dictionary: "arithmetic",
        name: "positive",
        version: 1
    )
    public static let relationEqual = SymbolID(dictionary: "relation", name: "equal", version: 1)
    public static let relationNotEqual = SymbolID(dictionary: "relation", name: "notEqual", version: 1)
    public static let relationLess = SymbolID(dictionary: "relation", name: "less", version: 1)
    public static let relationLessEqual = SymbolID(dictionary: "relation", name: "lessEqual", version: 1)
    public static let relationGreater = SymbolID(dictionary: "relation", name: "greater", version: 1)
    public static let relationGreaterEqual = SymbolID(dictionary: "relation", name: "greaterEqual", version: 1)
    public static let logicAnd = SymbolID(dictionary: "logic", name: "and", version: 1)
    public static let logicOr = SymbolID(dictionary: "logic", name: "or", version: 1)
    public static let logicXor = SymbolID(dictionary: "logic", name: "xor", version: 1)
    public static let logicNot = SymbolID(dictionary: "logic", name: "not", version: 1)
    public static let bitwiseAnd = SymbolID(dictionary: "bitwise", name: "and", version: 1)
    public static let bitwiseOr = SymbolID(dictionary: "bitwise", name: "or", version: 1)
    public static let bitwiseXor = SymbolID(dictionary: "bitwise", name: "xor", version: 1)
    public static let bitwiseShiftLeft = SymbolID(
        dictionary: "bitwise",
        name: "shiftLeft",
        version: 1
    )
    public static let bitwiseShiftRight = SymbolID(
        dictionary: "bitwise",
        name: "shiftRight",
        version: 1
    )
    public static let relationCompare = SymbolID(
        dictionary: "relation",
        name: "compare",
        version: 1
    )
    public static let arithmeticIntegerDivide = SymbolID(
        dictionary: "arithmetic",
        name: "integerDivide",
        version: 1
    )
    public static let arithmeticIncrement = SymbolID(
        dictionary: "arithmetic",
        name: "increment",
        version: 1
    )
    public static let arithmeticDecrement = SymbolID(
        dictionary: "arithmetic",
        name: "decrement",
        version: 1
    )
    public static let collectionIndex = SymbolID(
        dictionary: "collections",
        name: "index",
        version: 1
    )
    public static let elementarySquareRoot = SymbolID(
        dictionary: "elementary",
        name: "squareRoot",
        version: 1
    )
    public static let elementaryLogarithm = SymbolID(
        dictionary: "elementary",
        name: "logarithm",
        version: 1
    )
    public static let elementaryAbsoluteValue = SymbolID(
        dictionary: "elementary",
        name: "absoluteValue",
        version: 1
    )
    public static let elementarySine = SymbolID(
        dictionary: "elementary",
        name: "sine",
        version: 1
    )
    public static let elementaryCosine = SymbolID(
        dictionary: "elementary",
        name: "cosine",
        version: 1
    )
    public static let elementaryTangent = SymbolID(
        dictionary: "elementary",
        name: "tangent",
        version: 1
    )
    public static let elementaryExponential = SymbolID(
        dictionary: "elementary",
        name: "exponential",
        version: 1
    )
    public static let elementaryHyperbolicSine = SymbolID(dictionary: "elementary", name: "hyperbolicSine", version: 1)
    public static let elementaryHyperbolicCosine = SymbolID(dictionary: "elementary", name: "hyperbolicCosine", version: 1)
    public static let elementaryHyperbolicTangent = SymbolID(dictionary: "elementary", name: "hyperbolicTangent", version: 1)
    public static let elementaryArcSine = SymbolID(dictionary: "elementary", name: "arcSine", version: 1)
    public static let elementaryArcCosine = SymbolID(dictionary: "elementary", name: "arcCosine", version: 1)
    public static let elementaryArcTangent = SymbolID(dictionary: "elementary", name: "arcTangent", version: 1)
    public static let elementaryArcTangent2 = SymbolID(
        dictionary: "elementary",
        name: "arcTangent2",
        version: 1
    )
    public static let gizmofy = SymbolID(dictionary: "experimental", name: "gizmofy")

    public static let program = SymbolID(dictionary: "program", name: "program")
    public static let module = SymbolID(dictionary: "program", name: "module")
    public static let sequence = SymbolID(dictionary: "program", name: "sequence")
    public static let binding = SymbolID(dictionary: "program", name: "binding")
    public static let assignment = SymbolID(dictionary: "program", name: "assignment")
    public static let print = SymbolID(dictionary: "program", name: "print")
    public static let ifThen = SymbolID(dictionary: "control", name: "ifThen")
    public static let forLoop = SymbolID(dictionary: "control", name: "forLoop")
    public static let list = SymbolID(dictionary: "collections", name: "list")
    public static let defaultStep = SymbolID(dictionary: "control", name: "defaultStep")

    public static let tensorLiteral = SymbolID(dictionary: "geometry", name: "tensorLiteral")
    public static let delimitedTensorLiteral = SymbolID(
        dictionary: "tensor",
        name: "delimitedLiteral",
        version: 1
    )
    public static let denseTensor = SymbolID(dictionary: "tensor", name: "dense", version: 1)
    public static let tensorIndex = SymbolID(dictionary: "geometry", name: "tensorIndex")
    public static let tensorMultiply = SymbolID(
        dictionary: "tensor",
        name: "multiply",
        version: 1
    )
    public static let reductionMean = SymbolID(
        dictionary: "reduction",
        name: "mean",
        version: 1
    )
    public static let calculusGradient = SymbolID(
        dictionary: "calculus",
        name: "gradient",
        version: 1
    )

    public static let geometryTensorProduct = SymbolID(
        dictionary: "geometry",
        name: "tensorProduct",
        version: 1
    )
    public static let geometryContraction = SymbolID(
        dictionary: "geometry",
        name: "contraction",
        version: 1
    )
    public static let geometryPairing = SymbolID(
        dictionary: "geometry",
        name: "pairing",
        version: 1
    )
    public static let geometryFlat = SymbolID(
        dictionary: "geometry",
        name: "flat",
        version: 1
    )
    public static let geometrySharp = SymbolID(
        dictionary: "geometry",
        name: "sharp",
        version: 1
    )
    public static let geometryDifferential = SymbolID(
        dictionary: "geometry",
        name: "differential",
        version: 1
    )
    public static let geometryGradient = SymbolID(
        dictionary: "geometry",
        name: "gradient",
        version: 1
    )

    /// Application of a callee that is itself an expression:
    /// `apply(callee, argument, ...)`.
    public static let geometryApply = SymbolID(
        dictionary: "geometry",
        name: "apply",
        version: 1
    )

    /// Attribute key carrying the argument written as `label = value` in a call.
    public static func namedArgument(_ label: String) -> SymbolID {
        SymbolID(dictionary: "argument", name: label)
    }

    /// Attribute key for a numeric literal whose spelling exceeds binary64.
    public static let literalSpelling = SymbolID(dictionary: "metadata", name: "literalSpelling")
    public static let sourcePath = SymbolID(dictionary: "metadata", name: "sourcePath")
}
