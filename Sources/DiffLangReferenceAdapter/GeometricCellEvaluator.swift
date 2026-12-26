import DiffLangAuthoringCore
import DiffLangSwiftCore
import Foundation

/// Type-checks coordinate-free `geometry` cells without selecting a numerical
/// backend. The textual result is suitable for the live-book preview.
public struct GeometricCellEvaluator: CellEvaluator, Sendable {
    public let language = "geometry"

    public init() {}

    public func evaluate(
        _ request: CellEvaluationRequest
    ) async throws -> CellEvaluationResult {
        do {
            let document = try GeometricDialectParser().parse(
                request.source,
                sourceName: "\(request.blockID).dlgeo"
            )
            var lines = document.bindings.map { binding in
                "\(binding.name): \(binding.type)"
            }
            lines.append(
                contentsOf: document.expressions.compactMap { expression in
                    guard expression.binding == nil else { return nil }
                    return "\(expression.sourceText): \(expression.inferredType)"
                }
            )
            return CellEvaluationResult(
                textualOutput: lines.isEmpty
                    ? "Geometric cell contains no declarations or expressions."
                    : lines.joined(separator: "\n")
            )
        } catch {
            throw DiffLangCellEvaluationError(error.localizedDescription)
        }
    }
}
