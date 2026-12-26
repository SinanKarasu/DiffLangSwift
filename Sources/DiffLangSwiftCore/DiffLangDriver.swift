import Foundation

public struct DiffLangRunResult: Sendable {
    public var program: ProgramUnit
    public var semanticProgram: SemanticNode
    public var executableProgram: DiffLangProgramIR
    public var summary: ParseSummary
    public var tracePreview: [String]
    public var hookCounts: (assignments: Int, prints: Int, calls: Int)

    public init(
        program: ProgramUnit,
        semanticProgram: SemanticNode? = nil,
        executableProgram: DiffLangProgramIR? = nil,
        summary: ParseSummary,
        tracePreview: [String],
        hookCounts: (assignments: Int, prints: Int, calls: Int)
    ) {
        self.program = program
        self.semanticProgram = semanticProgram ?? ParserSemanticBridge().lower(program)
        self.executableProgram = executableProgram ?? ParserExecutableBridge().lower(program)
        self.summary = summary
        self.tracePreview = tracePreview
        self.hookCounts = hookCounts
    }
}

public struct DiffLangDriver {
    public init() {}

    public func parseFile(at path: String) throws -> DiffLangRunResult {
        let source = try String(contentsOfFile: path, encoding: .utf8)
        return parseSource(source, sourcePath: path)
    }

    public func parseSource(_ source: String, sourcePath: String? = nil) -> DiffLangRunResult {
        let parser = DiffLangParserEngine()
        let program = parser.parse(source: source, sourcePath: sourcePath)

        let summaryListener = DiffLangSummaryListener()
        let traceListener = ExecutionTraceListener()
        ProgramWalker.walk(program, listeners: [summaryListener, traceListener])

        let symbolVisitor = DiffLangSymbolVisitor()
        symbolVisitor.visit(program)

        var summary = summaryListener.summary
        for variable in symbolVisitor.variableNames {
            summary.addVariableName(variable)
        }
        for call in symbolVisitor.callNames {
            summary.addCallName(call)
        }

        let hooksCounter = HooksCounter()
        let visitor = LegacyExecutionVisitor(hooks: hooksCounter)
        visitor.visit(program)

        return DiffLangRunResult(
            program: program,
            semanticProgram: ParserSemanticBridge().lower(program),
            executableProgram: ParserExecutableBridge().lower(program),
            summary: summary,
            tracePreview: traceListener.tracePreview(maxLines: 5),
            hookCounts: (hooksCounter.assignments, hooksCounter.prints, hooksCounter.calls)
        )
    }
}

private final class HooksCounter: ExecutionHooks {
    var assignments = 0
    var prints = 0
    var calls = 0

    func onAssignment(target: String, op: String, value: String) {
        assignments += 1
    }

    func onPrint(renderedArgs: String) {
        prints += 1
    }

    func onCall(callee: String, renderedArgs: String) {
        calls += 1
    }
}
