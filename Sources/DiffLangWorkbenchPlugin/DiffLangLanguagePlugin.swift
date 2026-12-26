import DiffLangSwiftCore
import Foundation
import LanguageWorkbenchCore

/// Thin adapter from the executable DiffLang IR/runtime to the
/// language-neutral workbench contract.
public struct DiffLangLanguagePlugin: LanguageWorkbenchPlugin {
    public static let sampleProgram = """
    // A tiny DiffLang program with a function and a subroutine.
    function square(x)
        return x * x
    end function

    sub announce(label, value)
        print label, value
    end sub

    program main
        let side = 12
        let area = square(side)
        announce("square(12) =", area)
        print "DiffLang program complete."
    end program
    """

    public let descriptor = WorkbenchPluginDescriptor(
        id: "org.difflang.workbench.runtime",
        displayName: "DiffLang Workbench",
        languageName: "DiffLang",
        fileExtensions: ["dl", "difflang"],
        capabilities: [.analysis, .execution, .interruption, .variableInspection]
    )

    public init() {}

    public func analyze(source: String) async -> WorkbenchAnalysis {
        let program = DiffLangParserEngine().parse(source: source)
        return Self.analysis(of: program)
    }

    public func run(_ request: WorkbenchRunRequest) async -> WorkbenchRunResult {
        let parsed = DiffLangDriver().parseSource(
            request.source,
            sourcePath: request.sourceName
        )
        let analysis = Self.analysis(of: parsed.program)
        guard !analysis.diagnostics.contains(where: { $0.severity == .error }) else {
            return WorkbenchRunResult(
                status: .failed,
                diagnostics: analysis.diagnostics,
                symbols: analysis.symbols
            )
        }

        var interpreter = DiffLangReferenceInterpreter(
            program: parsed.executableProgram
        )
        let execution = interpreter.run(entryPoint: request.entryPoint)
        return WorkbenchRunResult(
            status: workbenchStatus(execution.status),
            transcript: execution.transcript,
            diagnostics: execution.diagnostics.map { diagnostic in
                WorkbenchDiagnostic(
                    severity: .error,
                    message: diagnostic.message,
                    source: workbenchSource(diagnostic.source)
                )
            },
            events: execution.events.map { event in
                WorkbenchRuntimeEvent(
                    id: event.id,
                    kind: workbenchEventKind(event.kind),
                    message: event.message,
                    source: workbenchSource(event.source),
                    module: event.module
                )
            },
            symbols: analysis.symbols,
            variables: execution.variables.mapValues(workbenchValue)
        )
    }

    private static func analysis(of program: ProgramUnit) -> WorkbenchAnalysis {
        let symbols = program.modules.map { module in
            WorkbenchSymbol(
                name: module.name,
                kind: workbenchKind(module.kind),
                parameters: module.parameters,
                source: WorkbenchSourcePosition(
                    line: module.location.line,
                    column: module.location.column
                )
            )
        }

        var diagnostics: [WorkbenchDiagnostic] = []
        var names: Set<String> = []
        for module in program.modules {
            let normalized = module.name.lowercased()
            if !names.insert(normalized).inserted {
                diagnostics.append(
                    WorkbenchDiagnostic(
                        severity: .error,
                        message: "Duplicate module '\(module.name)'.",
                        source: WorkbenchSourcePosition(line: module.location.line)
                    )
                )
            }
        }

        if !program.modules.contains(where: { $0.kind == .program }) {
            diagnostics.append(
                WorkbenchDiagnostic(
                    severity: .error,
                    message: "A runnable document needs a program module."
                )
            )
        }

        return WorkbenchAnalysis(symbols: symbols, diagnostics: diagnostics)
    }

    private static func workbenchKind(_ kind: ModuleKind) -> WorkbenchSymbolKind {
        switch kind {
        case .program: .program
        case .function: .function
        case .subroutine: .subroutine
        case .unknown: .unknown
        }
    }

    private func workbenchStatus(
        _ status: DiffLangExecutionStatus
    ) -> WorkbenchRunStatus {
        switch status {
        case .completed: .completed
        case .stopped: .stopped
        case .failed: .failed
        }
    }

    private func workbenchSource(
        _ source: SourceLocation
    ) -> WorkbenchSourcePosition {
        WorkbenchSourcePosition(line: source.line, column: source.column)
    }

    private func workbenchEventKind(
        _ kind: DiffLangExecutionEventKind
    ) -> WorkbenchRuntimeEventKind {
        switch kind {
        case .runStarted: .runStarted
        case .moduleEntered: .moduleEntered
        case .statementWillExecute: .statementWillExecute
        case .variableChanged: .variableChanged
        case .output: .output
        case .moduleExited: .moduleExited
        case .runFinished: .runFinished
        case .runStopped: .runStopped
        case .failure: .failure
        }
    }

    private func workbenchValue(_ value: DiffLangValue) -> WorkbenchValue {
        switch value {
        case .real(let value): return .number(value)
        case .integer(let value): return .number(Double(value) ?? .nan)
        case .string(let value): return .text(value)
        case .boolean(let value): return .boolean(value)
        case .tensor, .tuple: return .text(value.description)
        case .void: return .void
        }
    }
}
