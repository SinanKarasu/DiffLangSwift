import Foundation

public enum OperatorArity: Hashable, Codable, Sendable {
    case exact(Int)
    case range(ClosedRange<Int>)
    case minimum(Int)
    case any

    public func accepts(_ count: Int) -> Bool {
        switch self {
        case .exact(let expected):
            return count == expected
        case .range(let allowed):
            return allowed.contains(count)
        case .minimum(let minimum):
            return count >= minimum
        case .any:
            return true
        }
    }
}

public enum OperatorRole: String, Hashable, Codable, Sendable {
    case application
    case binder
    case constant
    case attribution
}

public enum OperatorTrait: String, Hashable, Codable, Sendable {
    case associative
    case commutative
    case idempotent
    case pure
}

public struct OperatorNotation: Hashable, Codable, Sendable {
    public var plainText: String?
    public var unicode: String?
    public var latex: String?
    public var aliases: [String]

    public init(
        plainText: String? = nil,
        unicode: String? = nil,
        latex: String? = nil,
        aliases: [String] = []
    ) {
        self.plainText = plainText
        self.unicode = unicode
        self.latex = latex
        self.aliases = aliases
    }

    public var acceptedSpellings: Set<String> {
        Set([plainText, unicode].compactMap { $0 } + aliases)
    }
}

public enum SemanticArchitectureError: Error, Equatable, Sendable {
    case duplicateOperator(SymbolID)
    case invalidArity(symbol: SymbolID, expected: OperatorArity, actual: Int)
    case unhandledOperator(pass: String, symbol: SymbolID)
    case unsupportedNode(pass: String, description: String)
    case unknownVariable(String)
}

extension SemanticArchitectureError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .duplicateOperator(let symbol):
            return "An operator named \(symbol) is already registered."
        case .invalidArity(let symbol, let expected, let actual):
            return "\(symbol) does not accept \(actual) argument(s); expected \(expected)."
        case .unhandledOperator(let pass, let symbol):
            return "The \(pass) pass has no handler for \(symbol)."
        case .unsupportedNode(let pass, let description):
            return "The \(pass) pass cannot process \(description)."
        case .unknownVariable(let name):
            return "No value was supplied for variable \(name)."
        }
    }
}

/// Semantic metadata and a factory for applications of one operator.
///
/// `OperatorCatalog` stores heterogeneous conforming values as
/// `any SemanticOperator`, allowing extensions to supply richer concrete
/// definitions without changing the semantic tree.
public protocol SemanticOperator: Sendable {
    var symbol: SymbolID { get }
    var role: OperatorRole { get }
    var arity: OperatorArity { get }
    var traits: Set<OperatorTrait> { get }
    var notation: OperatorNotation? { get }

    func makeApplication(arguments: [SemanticNode]) throws -> SemanticNode
}

public extension SemanticOperator {
    func makeApplication(arguments: [SemanticNode]) throws -> SemanticNode {
        guard arity.accepts(arguments.count) else {
            throw SemanticArchitectureError.invalidArity(
                symbol: symbol,
                expected: arity,
                actual: arguments.count
            )
        }
        return .application(operator: symbol, arguments: arguments)
    }
}

public struct OperatorDefinition: SemanticOperator {
    public var symbol: SymbolID
    public var role: OperatorRole
    public var arity: OperatorArity
    public var traits: Set<OperatorTrait>
    public var notation: OperatorNotation?

    public init(
        symbol: SymbolID,
        role: OperatorRole = .application,
        arity: OperatorArity = .any,
        traits: Set<OperatorTrait> = [],
        notation: OperatorNotation? = nil
    ) {
        self.symbol = symbol
        self.role = role
        self.arity = arity
        self.traits = traits
        self.notation = notation
    }
}

/// A proof that operator definitions can be concrete extension types rather
/// than entries in a central enum.
public struct GizmoficationOperator: SemanticOperator {
    public let symbol = SemanticSymbols.gizmofy
    public let role = OperatorRole.application
    public let arity = OperatorArity.exact(1)
    public let traits: Set<OperatorTrait> = [.pure]
    public let notation: OperatorNotation? = OperatorNotation(
        plainText: "gizmofy",
        latex: #"\operatorname{gizmofy}"#
    )

    public init() {}
}

public struct OperatorCatalog: Sendable {
    private var definitions: [SymbolID: any SemanticOperator] = [:]

    public init() {}

    public init(_ definitions: [any SemanticOperator]) throws {
        for definition in definitions {
            try register(definition)
        }
    }

    public var symbols: Set<SymbolID> {
        Set(definitions.keys)
    }

    public mutating func register(_ definition: any SemanticOperator) throws {
        guard definitions[definition.symbol] == nil else {
            throw SemanticArchitectureError.duplicateOperator(definition.symbol)
        }
        definitions[definition.symbol] = definition
    }

    public func definition(for symbol: SymbolID) -> (any SemanticOperator)? {
        definitions[symbol]
    }

    public func symbol(forNotation spelling: String) -> SymbolID? {
        definitions.values.first { definition in
            definition.notation?.acceptedSpellings.contains(spelling) == true
        }?.symbol
    }

    public func makeApplication(
        of symbol: SymbolID,
        arguments: [SemanticNode]
    ) throws -> SemanticNode {
        guard let definition = definitions[symbol] else {
            throw SemanticArchitectureError.unhandledOperator(
                pass: "operator catalog",
                symbol: symbol
            )
        }
        return try definition.makeApplication(arguments: arguments)
    }
}

public extension OperatorCatalog {
    static func core() throws -> Self {
        try Self([
            OperatorDefinition(
                symbol: SemanticSymbols.arithmeticAdd,
                arity: .minimum(2),
                traits: [.associative, .commutative, .pure],
                notation: OperatorNotation(plainText: "+", latex: "+")
            ),
            OperatorDefinition(
                symbol: SemanticSymbols.arithmeticMultiply,
                arity: .minimum(2),
                traits: [.associative, .commutative, .pure],
                notation: OperatorNotation(plainText: "*", latex: #"\cdot"#)
            ),
            OperatorDefinition(
                symbol: SemanticSymbols.arithmeticSubtract,
                arity: .exact(2),
                traits: [.pure],
                notation: OperatorNotation(plainText: "-", latex: "-")
            ),
            OperatorDefinition(
                symbol: SemanticSymbols.arithmeticPower,
                arity: .exact(2),
                traits: [.pure],
                notation: OperatorNotation(plainText: "^", latex: "^")
            ),
            OperatorDefinition(
                symbol: SemanticSymbols.tensorMultiply,
                arity: .exact(2),
                traits: [.pure],
                notation: OperatorNotation(
                    plainText: "tensorMultiply",
                    latex: #"\mathbin{\boldsymbol{\cdot}}"#
                )
            ),
            OperatorDefinition(
                symbol: SemanticSymbols.reductionMean,
                arity: .exact(1),
                traits: [.pure],
                notation: OperatorNotation(
                    plainText: "mean",
                    latex: #"\operatorname{mean}"#
                )
            ),
            OperatorDefinition(
                symbol: SemanticSymbols.calculusGradient,
                arity: .exact(2),
                traits: [.pure],
                notation: OperatorNotation(plainText: "gradient", latex: #"\nabla"#)
            ),
            OperatorDefinition(
                symbol: SemanticSymbols.geometryTensorProduct,
                arity: .exact(2),
                traits: [.associative, .pure],
                notation: OperatorNotation(
                    plainText: "tensorProduct",
                    unicode: "⊗",
                    latex: #"\otimes"#,
                    aliases: ["otimes"]
                )
            ),
            OperatorDefinition(
                symbol: SemanticSymbols.geometryContraction,
                arity: .exact(3),
                traits: [.pure],
                notation: OperatorNotation(
                    plainText: "contract",
                    latex: #"\operatorname{contract}"#
                )
            ),
            OperatorDefinition(
                symbol: SemanticSymbols.geometryPairing,
                arity: .exact(2),
                traits: [.pure],
                notation: OperatorNotation(
                    plainText: "pair",
                    unicode: "⟨·,·⟩",
                    latex: #"\langle\cdot,\cdot\rangle"#
                )
            ),
            OperatorDefinition(
                symbol: SemanticSymbols.geometryFlat,
                arity: .exact(2),
                traits: [.pure],
                notation: OperatorNotation(
                    plainText: "flat",
                    unicode: "♭",
                    latex: #"\flat"#
                )
            ),
            OperatorDefinition(
                symbol: SemanticSymbols.geometrySharp,
                arity: .exact(2),
                traits: [.pure],
                notation: OperatorNotation(
                    plainText: "sharp",
                    unicode: "♯",
                    latex: #"\sharp"#
                )
            ),
            OperatorDefinition(
                symbol: SemanticSymbols.geometryDifferential,
                arity: .exact(2),
                traits: [.pure],
                notation: OperatorNotation(
                    plainText: "differential",
                    unicode: "d",
                    latex: #"\mathrm{d}"#
                )
            ),
            OperatorDefinition(
                symbol: SemanticSymbols.geometryGradient,
                arity: .exact(3),
                traits: [.pure],
                notation: OperatorNotation(
                    plainText: "geometricGradient",
                    unicode: "∇",
                    latex: #"\operatorname{grad}"#,
                    aliases: ["grad"]
                )
            ),
            GizmoficationOperator()
        ])
    }
}
