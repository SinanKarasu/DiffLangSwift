import Foundation

public enum ParametricSurfaceError: Error, Hashable, Sendable {
    case notASurfaceFormula
    case notASurfaceMap(String)
    case noCoordinateFormula(map: String, reason: String)
}

extension ParametricSurfaceError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .notASurfaceFormula:
            "Enter one expression in x and y, or three in brackets, such as [cos(u), sin(u), v]."
        case .notASurfaceMap(let name):
            "'\(name)' is not a map from a surface into three-dimensional Euclidean space."
        case .noCoordinateFormula(let map, let reason):
            "'\(map)' has no coordinate formula, because of \(reason)."
        }
    }
}

/// A map r: R² → R³ given by three coordinate expressions.
public struct ParametricSurface: Hashable, Codable, Sendable {
    public let coordinates: [ChartCoordinate]
    public let components: [SemanticNode]
    public var parameters: [String] { coordinates.map(\.name) }

    /// Reads a map that a program declares on a chart of a surface, such as
    /// `map F on uv → E3 = coordinates(space, [u, v, u*v])`. Maps, constants and changes
    /// of coordinates it uses are substituted. The result is in Cartesian coordinates.
    public init(map name: String, in result: GeometryExecutionResult) throws {
        guard case .map(let map) = result.bindings[name], let chart = map.chart, chart.coordinates.count == 2 else {
            throw ParametricSurfaceError.notASurfaceMap(name)
        }
        var atlas = GeometryAtlas()
        result.bindings.values.forEach { atlas.insert($0) }
        let lowering = CoordinateLowering(atlas: atlas, arithmetic: Binary64Arithmetic())
        do {
            guard case .point(let target, let formulas) = try lowering.value(of: map),
                  let space = atlas.canonicalChart(containing: target.manifold), space.coordinates.count == 3 else {
                throw ParametricSurfaceError.notASurfaceMap(name)
            }
            components = try lowering.convert(formulas, from: target, to: space)
        } catch let error as CoordinateLoweringError {
            throw ParametricSurfaceError.noCoordinateFormula(map: name, reason: error.reason)
        }
        coordinates = chart.coordinates
    }

    /// Reads a formula in canonical geometry syntax. A scalar expression in x and
    /// y is the graph (x, y, f(x, y)); an array of three expressions in u and v
    /// gives the coordinates directly.
    public init(formula: String) throws {
        let statements = try GeometryProgramParser().parse(formula).statements
        guard statements.count == 1, case .expression(let node) = statements[0].form else {
            throw ParametricSurfaceError.notASurfaceFormula
        }
        if case .application(SemanticSymbols.list, let entries) = node {
            guard entries.count == 3 else { throw ParametricSurfaceError.notASurfaceFormula }
            coordinates = Self.unbounded("u", "v")
            components = entries
        } else {
            coordinates = Self.unbounded("x", "y")
            components = [.variable("x"), .variable("y"), node]
        }
    }

    private static func unbounded(_ names: String...) -> [ChartCoordinate] {
        names.map { ChartCoordinate(name: $0, lowerBound: nil, upperBound: nil) }
    }

    /// Compiles r, ∂r/∂(first) and ∂r/∂(second) into one kernel with nine outputs,
    /// in that order. The derivative comes from the caller, so this module does
    /// not depend on a particular computer algebra system.
    public func jacobianKernel(
        derivative: (_ expression: SemanticNode, _ variable: String) throws -> SemanticNode
    ) throws -> ScalarKernel {
        // Compile the formula alone first: an unknown name is then reported in the
        // user's terms, not as a failure inside the derivative.
        _ = try ScalarKernel(outputs: components, parameters: parameters)
        let partials = try parameters.flatMap { parameter in
            try components.map { try derivative($0, parameter) }
        }
        return try ScalarKernel(outputs: components + partials, parameters: parameters)
    }
}
