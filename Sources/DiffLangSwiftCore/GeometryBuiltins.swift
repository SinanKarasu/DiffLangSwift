import Foundation

/// Surface names of the canonical geometry language's built-in functions and
/// the operator identities they lower to.
///
/// Parsing resolves a built-in call to its symbol, so a backend can recognize
/// `sin(x)` without knowing source spellings. Map parameters may still reuse one
/// of these names; the reference evaluator checks for that shadowing.
public enum GeometryBuiltins {
    private static let elementary: [String: SymbolID] = [
        "sin": SemanticSymbols.elementarySine,
        "cos": SemanticSymbols.elementaryCosine,
        "tan": SemanticSymbols.elementaryTangent,
        "sqrt": SemanticSymbols.elementarySquareRoot,
        "exp": SemanticSymbols.elementaryExponential,
        "log": SemanticSymbols.elementaryLogarithm,
        "abs": SemanticSymbols.elementaryAbsoluteValue,
        "sinh": SemanticSymbols.elementaryHyperbolicSine,
        "cosh": SemanticSymbols.elementaryHyperbolicCosine,
        "tanh": SemanticSymbols.elementaryHyperbolicTangent,
        "asin": SemanticSymbols.elementaryArcSine,
        "acos": SemanticSymbols.elementaryArcCosine,
        "atan": SemanticSymbols.elementaryArcTangent,
        "atan2": SemanticSymbols.elementaryArcTangent2,
        "differential": SemanticSymbols.geometryDifferential
    ]

    private static let geometric = [
        "Euclidean", "cartesian", "coordinates", "components", "tangentVector",
        "convert", "metricMatrix", "norm", "dot", "complexStructure", "interval", "plot", "jacobian",
        "velocity", "acceleration", "unitTangent", "speed", "curvature", "torsion", "arcLength"
    ]

    private static let symbols: [String: SymbolID] = elementary.merging(
        geometric.map { ($0, SymbolID(dictionary: "geometry", name: $0, version: 1)) },
        uniquingKeysWith: { first, _ in first }
    )

    private static let namesBySymbol = Dictionary(
        uniqueKeysWithValues: symbols.map { ($0.value, $0.key) }
    )

    public static let names = Set(symbols.keys)

    public static func symbol(named name: String) -> SymbolID? { symbols[name] }
    public static func name(of symbol: SymbolID) -> String? { namesBySymbol[symbol] }

    /// `pi` and `π` stay variables in the tree because a parameter may shadow them.
    public static func constant(named name: String) -> Double? {
        name == "pi" || name == "π" ? Double.pi : nil
    }
}
