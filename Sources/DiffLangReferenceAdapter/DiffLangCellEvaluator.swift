import DiffLangAuthoringCore
import DiffLangSwiftCore
import Foundation

public struct DiffLangCellEvaluationError: Error, Hashable, Sendable {
    public var message: String

    public init(_ message: String) {
        self.message = message
    }
}

extension DiffLangCellEvaluationError: LocalizedError {
    public var errorDescription: String? { message }
}

/// Executes `difflang` authoring cells through the portable reference runtime.
public struct DiffLangCellEvaluator: CellEvaluator, Sendable {
    public let language: String

    public init(language: String = "difflang") {
        self.language = language.lowercased()
    }

    public func evaluate(
        _ request: CellEvaluationRequest
    ) async throws -> CellEvaluationResult {
        let parser = DiffLangParserEngine()
        let initial = parser.parse(
            source: request.source,
            sourcePath: "\(request.blockID).dl"
        )
        let source: String
        if initial.modules.count == 1, initial.modules[0].kind == .unknown {
            source = """
            program cell
            \(request.source)
            end program
            """
        } else {
            source = request.source
        }

        let parsed = DiffLangDriver().parseSource(
            source,
            sourcePath: "\(request.blockID).dl"
        )
        var interpreter = DiffLangReferenceInterpreter(
            program: parsed.executableProgram
        )
        let result = interpreter.run()
        guard result.status == .completed else {
            let message = result.diagnostics.map { diagnostic in
                diagnostic.source.line > 0
                    ? "Line \(diagnostic.source.line): \(diagnostic.message)"
                    : diagnostic.message
            }.joined(separator: "\n")
            throw DiffLangCellEvaluationError(
                message.isEmpty ? "DiffLang cell execution failed." : message
            )
        }

        let output = result.transcript.trimmingCharacters(in: .newlines)
        return CellEvaluationResult(
            textualOutput: output.isEmpty
                ? "DiffLang cell completed."
                : output
        )
    }
}
