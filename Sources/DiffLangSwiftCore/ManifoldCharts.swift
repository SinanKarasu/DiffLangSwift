import Foundation
import ANTLRLanguageCore
@preconcurrency import Antlr4

/// The first chart slice uses real smooth manifolds and open coordinate ranges.
/// A range is coordinate metadata, not a metric or a proof of chart compatibility.
public struct ChartCoordinate: Hashable, Codable, Sendable {
    public let name: String
    /// Nil denotes an unbounded endpoint; lower/upper position supplies its sign.
    public let lowerBound: Double?
    public let upperBound: Double?
}

public struct ManifoldChart: Hashable, Codable, Sendable {
    public let name: String
    public let manifold: String
    public let coordinates: [ChartCoordinate]
    public let source: SourceLocation
}

public struct ManifoldChartDocument: Hashable, Codable, Sendable {
    public let manifolds: [ManifoldType]
    public let charts: [ManifoldChart]
}

/// ANTLR-backed declaration lowering for the manifold/chart foundation.
/// Other geometric statements remain the responsibility of the older dialect
/// parser until its full generated-visitor migration is complete.
public struct ManifoldChartParser: Sendable {
    public init() {}

    public func parse(_ source: String) throws -> ManifoldChartDocument {
        let assessment = DiffLangSyntaxService().assess(source, as: .geometricDocument)
        guard assessment.disposition == .complete else {
            throw ANTLRSemanticLoweringError.syntax(assessment)
        }
        return try ANTLRRuntimeAccess.withLock {
            let lexer = DiffLangLexer(ANTLRInputStream(source))
            lexer.removeErrorListeners()
            let parser = try DiffLangParser(CommonTokenStream(lexer))
            parser.removeErrorListeners()
            let root = try parser.geometricDocument()
            var manifolds: [ManifoldType] = []
            var charts: [ManifoldChart] = []
            var names: Set<String> = []
            for line in root.geometricLine() {
                let location = SourceLocation(
                    line: line.getStart()?.getLine() ?? 1,
                    column: (line.getStart()?.getCharPositionInLine() ?? 0) + 1
                )
                func fail(_ message: String) -> GeometricDialectError {
                    GeometricDialectError(message, source: location)
                }
                guard let declaration = line.geometricDeclaration() else {
                    throw fail("This foundation accepts manifold and chart declarations only.")
                }
                if declaration.MANIFOLD() != nil {
                    let name = declaration.identifier(0)!.getText()
                    guard let dimension = Int(declaration.dimension()!.getText()),
                          dimension > 0 else {
                        throw fail("A chart-backed manifold requires a positive concrete dimension.")
                    }
                    guard names.insert(name).inserted else {
                        throw fail("The name '\(name)' is already declared.")
                    }
                    manifolds.append(ManifoldType(name: name, dimension: .fixed(dimension)))
                } else if let chart = declaration.chartDeclaration() {
                    let name = chart.identifier(0)!.getText()
                    let manifoldName = chart.identifier(1)!.getText()
                    guard let manifold = manifolds.first(where: { $0.name == manifoldName }) else {
                        throw fail("Unknown manifold '\(manifoldName)'; declare it before its chart.")
                    }
                    guard names.insert(name).inserted else {
                        throw fail("The name '\(name)' is already declared.")
                    }
                    var coordinateNames: Set<String> = []
                    var coordinates: [ChartCoordinate] = []
                    for coordinate in chart.chartCoordinate() {
                        let symbol = coordinate.identifier()!.getText()
                        guard coordinateNames.insert(symbol).inserted else {
                            throw fail("Repeated coordinate '\(symbol)' in chart '\(name)'.")
                        }
                        let bounds = coordinate.coordinateBound()
                        func bound(_ index: Int) throws -> Double {
                            guard let value = coordinateBoundValue(bounds[index], source: source) else {
                                throw fail("Coordinate bounds must be finite constants or explicit infinity.")
                            }
                            return value
                        }
                        let lower = bounds.isEmpty ? -Double.infinity : try bound(0)
                        let upper = bounds.isEmpty ? Double.infinity : try bound(1)
                        guard lower < upper else {
                            throw fail("Coordinate '\(symbol)' requires a nonempty open interval.")
                        }
                        coordinates.append(ChartCoordinate(
                            name: symbol,
                            lowerBound: lower.isInfinite ? nil : lower,
                            upperBound: upper.isInfinite ? nil : upper
                        ))
                    }
                    guard manifold.dimension == .fixed(coordinates.count) else {
                        throw fail("Chart '\(name)' coordinate count must equal its manifold dimension.")
                    }
                    charts.append(ManifoldChart(
                        name: name, manifold: manifoldName,
                        coordinates: coordinates, source: location
                    ))
                } else {
                    throw fail("This foundation accepts manifold and chart declarations only.")
                }
            }
            return ManifoldChartDocument(manifolds: manifolds, charts: charts)
        }
    }
}
