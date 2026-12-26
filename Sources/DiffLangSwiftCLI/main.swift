import DiffLangSwiftCore
import DiffLangSymEngineAdapter
import Foundation

enum Mode {
    case summary
    case emitIR
    case run
    case checkGeometry
    case checkCharts
    case runGeometry
    case showGeometry
    case analyzeExpression
}

let arguments = Array(CommandLine.arguments.dropFirst())
let mode: Mode
let inputPath: String

switch arguments.first {
case "--run-geometry":
    mode = .runGeometry
    inputPath = arguments.count > 1 ? arguments[1] : ""
case "--show-geometry":
    mode = .showGeometry
    inputPath = arguments.count > 1 ? arguments[1] : ""
case "--check-charts":
    mode = .checkCharts
    inputPath = arguments.count > 1 ? arguments[1] : ""
case "--emit-ir":
    mode = .emitIR
    inputPath = arguments.count > 1 ? arguments[1] : ""
case "--run":
    mode = .run
    inputPath = arguments.count > 1 ? arguments[1] : ""
case "--check-geometry":
    mode = .checkGeometry
    inputPath = arguments.count > 1 ? arguments[1] : ""
case "--analyze-expression":
    mode = .analyzeExpression
    inputPath = arguments.count > 1 ? arguments[1] : ""
default:
    mode = .summary
    inputPath = arguments.first ?? ""
}

guard !inputPath.isEmpty else {
    print(
        "Usage: difflangswift "
            + "[--emit-ir | --run | --run-geometry | --show-geometry | --check-geometry | --check-charts] path/to/source\n"
            + "       difflangswift --analyze-expression 'expression'"
    )
    exit(2)
}

let driver = DiffLangDriver()

do {
    switch mode {
    case .runGeometry:
        let source = try String(contentsOfFile: inputPath, encoding: .utf8)
        let program = try GeometryProgramParser().parse(source)
        let result = try GeometryReferenceRuntime(symbolics: SymEngineDifferentiator()).run(program)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        // Maps retain lexical captures in memory; present evaluated values only
        // to avoid a verbose recursively expanded environment in CLI output.
        let printable = GeometryExecutionResult(formatVersion: result.formatVersion,
            bindings: result.bindings.filter {
                switch $0.value {
                case .map, .transition: false
                case .manifold(let manifold): manifold.region == nil
                default: true
                }
            },
            displays: result.displays)
        print(String(decoding: try encoder.encode(printable), as: UTF8.self))
    case .showGeometry:
        let source = try String(contentsOfFile: inputPath, encoding: .utf8)
        let program = try GeometryProgramParser().parse(source)
        print(try GeometryReferenceRuntime(symbolics: SymEngineDifferentiator()).run(program).textualOutput)
    case .checkCharts:
        let source = try String(contentsOfFile: inputPath, encoding: .utf8)
        let document = try ManifoldChartParser().parse(source)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        print(String(decoding: try encoder.encode(document), as: UTF8.self))
    case .analyzeExpression:
        let report = try MathSensibilityAnalyzer().analyzeExpression(inputPath)
        print("DiffLang math sensibility")
        print("expression=\(inputPath)")
        print("type=\(report.inferredType?.description ?? "unknown")")
        print("dimension=\(report.inferredDimension?.description ?? "unknown")")
        for diagnostic in report.diagnostics {
            let range = diagnostic.span.map {
                " utf16=\($0.utf16Location)..<\($0.utf16Location + $0.utf16Length)"
            } ?? ""
            print(
                "\(diagnostic.severity.rawValue)[\(diagnostic.code)]"
                    + " evidence=\(diagnostic.evidence.rawValue)\(range):"
                    + " \(diagnostic.message)"
            )
        }
        for obligation in report.obligations {
            print("obligation[\(obligation.state.rawValue)]: \(obligation.reason)")
        }

    case .checkGeometry:
        let source = try String(
            contentsOf: URL(fileURLWithPath: inputPath),
            encoding: .utf8
        )
        let document = try GeometricDialectParser().parse(
            source,
            sourceName: inputPath
        )
        print("DiffLang geometric type check")
        print("source=\(inputPath)")
        for binding in document.bindings {
            print("\(binding.name): \(binding.type)")
        }
        for expression in document.expressions where expression.binding == nil {
            print("\(expression.sourceText): \(expression.inferredType)")
        }

    case .emitIR, .run, .summary:
        let result = try driver.parseFile(at: inputPath)

        switch mode {
        case .emitIR:
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
            let data = try encoder.encode(result.executableProgram)
            guard let json = String(data: data, encoding: .utf8) else {
                throw CocoaError(.fileWriteInapplicableStringEncoding)
            }
            print(json)

        case .run:
            var interpreter = DiffLangReferenceInterpreter(
                program: result.executableProgram
            )
            let execution = interpreter.run()
            if !execution.transcript.isEmpty {
                print(execution.transcript, terminator: "")
            }
            for diagnostic in execution.diagnostics {
                let prefix = diagnostic.source.line > 0
                    ? "line \(diagnostic.source.line): "
                    : ""
                print("error: \(prefix)\(diagnostic.message)")
            }
            if execution.status != .completed {
                exit(1)
            }

        case .summary:
            print("DiffLangSwift parse summary")
            print("source=\(inputPath)")
            print("irFormatVersion=\(result.executableProgram.formatVersion)")
            print("modules=\(result.summary.modules)")
            print("statements=\(result.summary.statements)")
            print("calls=\(result.summary.calls)")
            print("moduleNames=\(Array(result.summary.moduleNames).sorted())")
            print("callNames=\(Array(result.summary.callNames).sorted())")
            print("variableNames=\(result.summary.variableNames.count)")
            print("visitorHooks.assignments=\(result.hookCounts.assignments)")
            print("visitorHooks.prints=\(result.hookCounts.prints)")
            print("visitorHooks.calls=\(result.hookCounts.calls)")

            if !result.tracePreview.isEmpty {
                print("listenerTracePreviewLines=\(result.tracePreview.count)")
                for line in result.tracePreview {
                    print("  \(line)")
                }
            }

        case .checkGeometry, .checkCharts, .runGeometry, .showGeometry:
            preconditionFailure("Handled before executable parsing")
        case .analyzeExpression:
            preconditionFailure("Handled before executable parsing")
        }
    }
} catch {
    print("error=\(error)")
    exit(1)
}
