import Foundation
import Markdown

public struct MarkdownAuthoringParser: AuthoringDocumentParsing {
    public var executableLanguages: Set<String>

    public init(
        executableLanguages: Set<String> = [
            "difflang", "difflang-legacy", "geometry", "julia", "morpho", "morphovu"
        ]
    ) {
        self.executableLanguages = Set(
            executableLanguages.map { $0.lowercased() }
        )
    }

    public func parse(_ source: String) -> AuthoringDocument {
        let markdown = Document(
            parsing: source,
            options: [.parseBlockDirectives, .parseSymbolLinks]
        )
        let sourceText = SourceText(source)
        var signatures: [String: Int] = [:]
        var blocks: [AuthoringBlock] = []

        for markup in markdown.children {
            let range = sourceRange(of: markup)
            let extracted = sourceText.slice(range)
            let classification = classify(markup, extractedSource: extracted)
            let signature = stableSignature(
                kind: classification.kind,
                source: classification.source
            )
            let occurrence = signatures[signature, default: 0]
            signatures[signature] = occurrence + 1

            blocks.append(
                AuthoringBlock(
                    id: "\(signature)-\(occurrence)",
                    kind: classification.kind,
                    source: classification.source,
                    sourceRange: range
                )
            )
        }

        return AuthoringDocument(source: source, blocks: blocks)
    }

    private func classify(
        _ markup: Markup,
        extractedSource: String
    ) -> (kind: AuthoringBlockKind, source: String) {
        if let codeBlock = markup as? CodeBlock {
            let code = codeBlock.code.trimmingCharacters(in: .newlines)
            let language = (codeBlock.language ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased()

            if language == "math" || language == "latex" || language == "tex" {
                return (.displayMath, code)
            }

            if executableLanguages.contains(language) {
                return (.executable(language: language), code)
            }

            return (.markdown, extractedSource)
        }

        if let directive = markup as? BlockDirective {
            return (.directive(name: directive.name), extractedSource)
        }

        let trimmed = extractedSource.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasPrefix("$$"),
           trimmed.hasSuffix("$$"),
           trimmed.count >= 4 {
            return (
                .displayMath,
                String(trimmed.dropFirst(2).dropLast(2))
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            )
        }

        if trimmed.hasPrefix(#"\["#),
           trimmed.hasSuffix(#"\]"#),
           trimmed.count >= 4 {
            return (
                .displayMath,
                String(trimmed.dropFirst(2).dropLast(2))
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            )
        }

        return (.markdown, extractedSource)
    }

    private func sourceRange(of markup: Markup) -> DocumentSourceRange {
        guard let range = markup.range else {
            return DocumentSourceRange(
                lowerBound: .init(line: 1, column: 1),
                upperBound: .init(line: 1, column: 1)
            )
        }

        return DocumentSourceRange(
            lowerBound: .init(
                line: range.lowerBound.line,
                column: range.lowerBound.column
            ),
            upperBound: .init(
                line: range.upperBound.line,
                column: range.upperBound.column
            )
        )
    }

    private func stableSignature(
        kind: AuthoringBlockKind,
        source: String
    ) -> String {
        let kindName: String
        switch kind {
        case .markdown:
            kindName = "markdown"
        case .displayMath:
            kindName = "math"
        case .executable(let language):
            kindName = "cell-\(language)"
        case .directive(let name):
            kindName = "directive-\(name)"
        }

        let normalized = source
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(
                of: #"\s+"#,
                with: " ",
                options: .regularExpression
            )
        let hash = fnv1a64("\(kindName)\u{0}\(normalized)")
        return "\(kindName)-\(String(hash, radix: 16))"
    }

    private func fnv1a64(_ value: String) -> UInt64 {
        var hash: UInt64 = 14_695_981_039_346_656_037
        for byte in value.utf8 {
            hash ^= UInt64(byte)
            hash &*= 1_099_511_628_211
        }
        return hash
    }
}

private struct SourceText {
    private let source: String
    private let lineStarts: [String.Index]

    init(_ source: String) {
        self.source = source
        var starts = [source.startIndex]
        var cursor = source.startIndex
        while cursor < source.endIndex {
            if source[cursor] == "\n" {
                starts.append(source.index(after: cursor))
            }
            cursor = source.index(after: cursor)
        }
        lineStarts = starts
    }

    func slice(_ range: DocumentSourceRange) -> String {
        guard let start = index(
            line: range.lowerBound.line,
            column: range.lowerBound.column
        ),
        let end = index(
            line: range.upperBound.line,
            column: range.upperBound.column
        ),
        start <= end else {
            return ""
        }

        return String(source[start..<end])
    }

    private func index(line: Int, column: Int) -> String.Index? {
        guard line >= 1, line <= lineStarts.count, column >= 1 else {
            return nil
        }

        let lineStart = lineStarts[line - 1]
        var cursor = lineStart
        var remaining = column - 1
        while remaining > 0, cursor < source.endIndex, source[cursor] != "\n" {
            cursor = source.index(after: cursor)
            remaining -= 1
        }
        return remaining == 0 ? cursor : nil
    }
}
