import DiffLangAuthoringCore
import DiffLangSwiftCore
import Foundation

/// Canonical `difflang` cells. Hosts explicitly select this evaluator instead
/// of the BASIC-compatible DiffLangCellEvaluator; no parser guessing/fallback.
public struct GeometryProgramCellEvaluator: CellEvaluator, Sendable {
    public let language = "difflang"

    private let symbolics: (any GeometrySymbolics)?

    /// With `symbolics`, curve derivatives are exact.
    public init(symbolics: (any GeometrySymbolics)? = nil) { self.symbolics = symbolics }

    public func evaluate(_ request: CellEvaluationRequest) async throws -> CellEvaluationResult {
        guard request.language == language else {
            throw DiffLangCellEvaluationError("Canonical geometry evaluator requires a difflang cell.")
        }
        do {
            let program = try GeometryProgramParser().parse(request.source)
            let result = try GeometryReferenceRuntime(symbolics: symbolics).run(program)
            return CellEvaluationResult(textualOutput: result.textualOutput)
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            throw DiffLangCellEvaluationError(error.localizedDescription)
        }
    }
}
