import DiffLangAuthoringCore
import JuliaCore
import JuliaProcessRuntime

/// Adapts the runtime-neutral JuliaCore boundary to executable authoring cells.
///
/// DiffLang's document model does not know whether Julia is a child process,
/// embedded library, or remote service. Swapping that implementation only
/// requires supplying a different `JuliaRuntime` here.
public struct JuliaCellEvaluator: CellEvaluator, Sendable {
  public let language = "julia"
  private let runtime: any JuliaRuntime

  public init(runtime: any JuliaRuntime = JuliaProcessRuntime()) {
    self.runtime = runtime
  }

  public func evaluate(
    _ request: CellEvaluationRequest
  ) async throws -> CellEvaluationResult {
    let result = try await runtime.evaluate(
      JuliaEvaluationRequest(
        id: request.blockID,
        source: request.source,
        sourceName: "\(request.blockID).jl"
      ))
    return CellEvaluationResult(textualOutput: result.textualOutput)
  }
}
