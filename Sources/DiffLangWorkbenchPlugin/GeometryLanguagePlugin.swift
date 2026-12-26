import DiffLangSwiftCore
import Foundation
import LanguageWorkbenchCore

/// Canonical .dlgeo adapter for the reusable source workbench.
public struct GeometryLanguagePlugin: LanguageWorkbenchPlugin {
    public static let sampleProgram = """
    let E2 = Euclidean(2)
    let c = cartesian(E2)
    map γ(t: Real) → E2 = coordinates(c, [t, t^2])
    let p = γ(1)
    let v = velocity(γ, 1)
    let κ = curvature(γ, 1)
    plot(γ, window = [-2, 2], samples = 17)
    """

    public let descriptor = WorkbenchPluginDescriptor(
        id: "org.difflang.workbench.geometry", displayName: "Geometry Workbench",
        languageName: "DiffLang Geometry", fileExtensions: ["dlgeo"],
        capabilities: [.analysis, .execution, .interruption, .variableInspection])

    private let symbolics: (any GeometrySymbolics)?

    /// With `symbolics`, curve derivatives are exact.
    public init(symbolics: (any GeometrySymbolics)? = nil) { self.symbolics = symbolics }

    public func analyze(source: String) async -> WorkbenchAnalysis {
        do {
            let program = try GeometryProgramParser().parse(source)
            let symbols = program.statements.compactMap { statement -> WorkbenchSymbol? in
                let name: String
                let kind: WorkbenchSymbolKind
                switch statement.form {
                case .manifold(let n, _), .binding(let n, _, _), .assignment(let n, _): name = n; kind = .variable
                case .chart(let c): name = c.name; kind = .variable
                case .openSubset(let n, _, _): name = n; kind = .variable
                case .transition(let source, let target, _): name = "\(source) → \(target)"; kind = .function
                case .map(let n, _, _, _, _, _): name = n; kind = .function
                case .expression: return nil
                }
                return WorkbenchSymbol(name: name, kind: kind,
                    source: .init(line: statement.source.line, column: statement.source.column))
            }
            return WorkbenchAnalysis(symbols: symbols)
        } catch { return WorkbenchAnalysis(diagnostics: [diagnostic(error)]) }
    }

    public func run(_ request: WorkbenchRunRequest) async -> WorkbenchRunResult {
        do {
            let program = try GeometryProgramParser().parse(request.source)
            let result = try GeometryReferenceRuntime(symbolics: symbolics).run(program)
            return WorkbenchRunResult(status: .completed, transcript: result.textualOutput,
                variables: result.bindings.mapValues { value in
                    switch value {
                    case .real(let n): return .number(n)
                    case .boolean(let b): return .boolean(b)
                    default: return .text(value.summary)
                    }
                })
        } catch is CancellationError { return WorkbenchRunResult(status: .stopped) }
        catch { return WorkbenchRunResult(status: .failed, diagnostics: [diagnostic(error)]) }
    }

    private func diagnostic(_ error: any Error) -> WorkbenchDiagnostic {
        let source = (error as? GeometricDialectError)?.source
        return WorkbenchDiagnostic(severity: .error, message: error.localizedDescription,
            source: source.map { .init(line: $0.line, column: $0.column) } ?? .unknown)
    }
}
