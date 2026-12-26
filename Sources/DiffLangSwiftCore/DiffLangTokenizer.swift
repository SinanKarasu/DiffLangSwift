import Foundation

public enum DiffTokenKind: Sendable {
    case keyword
    case identifier
    case stringLiteral
    case number
    case symbol
    case newline
    case unknown
}

public struct DiffToken: Sendable {
    public var kind: DiffTokenKind
    public var lexeme: String
    public var line: Int
    public var column: Int

    public init(kind: DiffTokenKind, lexeme: String, line: Int, column: Int) {
        self.kind = kind
        self.lexeme = lexeme
        self.line = line
        self.column = column
    }
}

public struct DiffLangTokenizer {
    private static let keywords: Set<String> = [
        "program", "sub", "function", "if", "then", "else", "for", "to", "step", "next",
        "while", "do", "until", "print", "input", "read", "return", "end", "let", "var",
        "manifold", "tensor", "type"
    ]

    public init() {}

    public func tokenize(_ source: String) -> [DiffToken] {
        var tokens: [DiffToken] = []
        let lines = source.split(whereSeparator: \ .isNewline)

        for (lineIndex, lineSlice) in lines.enumerated() {
            let lineNumber = lineIndex + 1
            let line = String(lineSlice)
            var column = 1

            let chunks = line.split(separator: " ", omittingEmptySubsequences: true)
            for chunkSlice in chunks {
                let chunk = String(chunkSlice)
                let lower = chunk.lowercased()

                let kind: DiffTokenKind
                if DiffLangTokenizer.keywords.contains(lower) {
                    kind = .keyword
                } else if chunk.first == "\"" && chunk.last == "\"" {
                    kind = .stringLiteral
                } else if Double(chunk) != nil {
                    kind = .number
                } else if chunk.range(of: #"^[A-Za-z_][A-Za-z0-9_$]*$"#, options: .regularExpression) != nil {
                    kind = .identifier
                } else if chunk.range(of: #"^[(){}\[\],:;.+\-*/%<>=!&|^]+$"#, options: .regularExpression) != nil {
                    kind = .symbol
                } else {
                    kind = .unknown
                }

                tokens.append(DiffToken(kind: kind, lexeme: chunk, line: lineNumber, column: column))
                column += chunk.count + 1
            }

            tokens.append(DiffToken(kind: .newline, lexeme: "\\n", line: lineNumber, column: max(1, line.count)))
        }

        return tokens
    }
}
