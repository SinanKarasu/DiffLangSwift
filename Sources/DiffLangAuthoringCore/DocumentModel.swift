import Foundation

public struct DocumentSourcePosition: Hashable, Codable, Sendable {
    public var line: Int
    public var column: Int

    public init(line: Int, column: Int) {
        self.line = line
        self.column = column
    }
}

public struct DocumentSourceRange: Hashable, Codable, Sendable {
    public var lowerBound: DocumentSourcePosition
    public var upperBound: DocumentSourcePosition

    public init(
        lowerBound: DocumentSourcePosition,
        upperBound: DocumentSourcePosition
    ) {
        self.lowerBound = lowerBound
        self.upperBound = upperBound
    }
}

public enum AuthoringBlockKind: Hashable, Codable, Sendable {
    case markdown
    case displayMath
    case executable(language: String)
    case directive(name: String)
}

public struct AuthoringBlock: Hashable, Codable, Sendable, Identifiable {
    public var id: String
    public var kind: AuthoringBlockKind
    public var source: String
    public var sourceRange: DocumentSourceRange

    public init(
        id: String,
        kind: AuthoringBlockKind,
        source: String,
        sourceRange: DocumentSourceRange
    ) {
        self.id = id
        self.kind = kind
        self.source = source
        self.sourceRange = sourceRange
    }
}

public struct AuthoringDocument: Hashable, Codable, Sendable {
    public var source: String
    public var blocks: [AuthoringBlock]

    public init(source: String, blocks: [AuthoringBlock]) {
        self.source = source
        self.blocks = blocks
    }
}

public protocol AuthoringDocumentParsing: Sendable {
    func parse(_ source: String) -> AuthoringDocument
}
