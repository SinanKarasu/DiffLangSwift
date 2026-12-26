import Foundation

public enum ParametricSurfaceError: Error, Hashable, Sendable {
    case notASurfaceFormula
}

extension ParametricSurfaceError: LocalizedError {
    public var errorDescription: String? {
        "Enter one expression in x and y, or three in brackets, such as [cos(u), sin(u), v]."
    }
}

/// A map r: R² → R³ given by three coordinate expressions.
public struct ParametricSurface: Hashable, Codable, Sendable {
    public let parameters: [String]
    public let components: [SemanticNode]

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
            parameters = ["u", "v"]
            components = entries
        } else {
            parameters = ["x", "y"]
            components = [.variable("x"), .variable("y"), node]
        }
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
