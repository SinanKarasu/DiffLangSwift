import ANTLRLanguageCore
import Foundation
@preconcurrency import Antlr4

/// DiffLang's language-specific entry rules. Generic ANTLR editor behavior
/// lives in ANTLRLanguageCore.
public enum DiffLangSyntaxMode: String, Hashable, Codable, Sendable {
    case geometryProgram
    case geometricDocument
    case executableProgram
    case expression

    fileprivate var antlrMode: ANTLRLanguageMode {
        ANTLRLanguageMode(rawValue: rawValue)
    }
}

public typealias DiffLangSyntaxDisposition = ANTLRSyntaxDisposition
public typealias DiffLangDiagnosticStage = ANTLRDiagnosticStage
public typealias DiffLangSyntaxDiagnostic = ANTLRSyntaxDiagnostic
public typealias DiffLangCompletionKind = ANTLRTokenKind
public typealias DiffLangTokenSpan = ANTLRTokenSpan
public typealias DiffLangTokenizationResult = ANTLRTokenizationResult

public struct DiffLangSyntaxAssessment: Hashable, Codable, Sendable {
    public var mode: DiffLangSyntaxMode
    public var disposition: DiffLangSyntaxDisposition
    public var diagnostics: [DiffLangSyntaxDiagnostic]

    public init(
        mode: DiffLangSyntaxMode,
        disposition: DiffLangSyntaxDisposition,
        diagnostics: [DiffLangSyntaxDiagnostic] = []
    ) {
        self.mode = mode
        self.disposition = disposition
        self.diagnostics = diagnostics
    }
}

/// A syntactically legal token at a cursor position.
///
/// `insertText` is empty for categories such as an identifier or number; the
/// host editor may combine those grammar candidates with names from its
/// semantic symbol table.
public struct DiffLangCompletionCandidate: Hashable, Codable, Sendable {
    public var tokenName: String
    public var displayText: String
    public var insertText: String
    public var kind: DiffLangCompletionKind

    public init(
        tokenName: String,
        displayText: String,
        insertText: String,
        kind: DiffLangCompletionKind
    ) {
        self.tokenName = tokenName
        self.displayText = displayText
        self.insertText = insertText
        self.kind = kind
    }
}

public struct DiffLangCompletionResult: Hashable, Codable, Sendable {
    public var mode: DiffLangSyntaxMode
    public var cursorUTF16Offset: Int
    public var candidates: [DiffLangCompletionCandidate]
    public var diagnosticsBeforeCursor: [DiffLangSyntaxDiagnostic]

    public init(
        mode: DiffLangSyntaxMode,
        cursorUTF16Offset: Int,
        candidates: [DiffLangCompletionCandidate],
        diagnosticsBeforeCursor: [DiffLangSyntaxDiagnostic] = []
    ) {
        self.mode = mode
        self.cursorUTF16Offset = cursorUTF16Offset
        self.candidates = candidates
        self.diagnosticsBeforeCursor = diagnosticsBeforeCursor
    }
}

/// Thin DiffLang adapter over the reusable ANTLR language service.
public struct DiffLangSyntaxService: Sendable {
    private static let genericService = ANTLRLanguageService(
        definition: .diffLang
    )

    public init() {}

    public func assess(
        _ source: String,
        as mode: DiffLangSyntaxMode
    ) -> DiffLangSyntaxAssessment {
        let result = Self.genericService.assess(source, mode: mode.antlrMode)
        return DiffLangSyntaxAssessment(
            mode: mode,
            disposition: result.disposition,
            diagnostics: result.diagnostics
        )
    }

    public func legalFollowTokens(
        in source: String,
        cursorUTF16Offset: Int,
        as mode: DiffLangSyntaxMode
    ) -> DiffLangCompletionResult {
        let result = Self.genericService.legalFollowTokens(
            in: source,
            cursorUTF16Offset: cursorUTF16Offset,
            mode: mode.antlrMode
        )
        return DiffLangCompletionResult(
            mode: mode,
            cursorUTF16Offset: result.cursorUTF16Offset,
            candidates: result.candidates.map {
                DiffLangCompletionCandidate(
                    tokenName: $0.tokenName,
                    displayText: $0.displayText,
                    insertText: $0.insertText,
                    kind: $0.kind
                )
            },
            diagnosticsBeforeCursor: result.diagnosticsBeforeCursor
        )
    }

    /// Provides lexical and hidden-channel spans for syntax coloring.
    public func tokenize(_ source: String) -> DiffLangTokenizationResult {
        Self.genericService.tokenize(source)
    }
}

private extension ANTLRLanguageDefinition {
    static var diffLang: ANTLRLanguageDefinition {
        ANTLRLanguageDefinition(
            languageID: "org.difflang",
            modes: Set(DiffLangSyntaxMode.allANTLRModes),
            vocabulary: DiffLangLexer.VOCABULARY,
            cursorTokenType: DiffLangLexer.CURSOR,
            lexicalErrorTokenTypes: [
                DiffLangLexer.UNCLOSED_STRING,
                DiffLangLexer.UNCLOSED_BLOCK_COMMENT,
                DiffLangLexer.ERROR_CHARACTER
            ],
            incompleteTokenTypes: [
                DiffLangLexer.UNCLOSED_STRING,
                DiffLangLexer.UNCLOSED_BLOCK_COMMENT
            ],
            tokenPresentations: DiffLangTokenPresentations.all,
            makeLexer: { DiffLangLexer($0) },
            makeParser: { try DiffLangParser($0) },
            parseEntryRule: { parser, mode in
                guard let parser = parser as? DiffLangParser else {
                    throw ANTLRLanguageDefinitionError(
                        "DiffLang received an incompatible generated parser."
                    )
                }
                switch mode.rawValue {
                case DiffLangSyntaxMode.geometryProgram.rawValue:
                    _ = try parser.geometryProgram()
                case DiffLangSyntaxMode.geometricDocument.rawValue:
                    _ = try parser.geometricDocument()
                case DiffLangSyntaxMode.executableProgram.rawValue:
                    _ = try parser.compilationUnit()
                case DiffLangSyntaxMode.expression.rawValue:
                    _ = try parser.expressionUnit()
                default:
                    throw ANTLRLanguageDefinitionError(
                        "Unknown DiffLang syntax mode '\(mode.rawValue)'."
                    )
                }
            }
        )
    }
}

private extension DiffLangSyntaxMode {
    static let allANTLRModes: [ANTLRLanguageMode] = [
        geometryProgram.antlrMode,
        geometricDocument.antlrMode,
        executableProgram.antlrMode,
        expression.antlrMode
    ]
}

private enum DiffLangTokenPresentations {
    static let all: [Int: ANTLRTokenPresentation] = {
        var values: [Int: ANTLRTokenPresentation] = [:]

        for type in DiffLangLexer.MANIFOLD...DiffLangLexer.FALSE {
            values[type] = ANTLRTokenPresentation(kind: .keyword)
        }
        values[DiffLangLexer.ARROW] = ANTLRTokenPresentation(kind: .operatorSymbol, preferredText: "→")
        for type in operators {
            values[type] = ANTLRTokenPresentation(kind: .operatorSymbol)
        }
        for type in punctuation {
            values[type] = ANTLRTokenPresentation(kind: .punctuation)
        }

        values[DiffLangLexer.IDENTIFIER] = ANTLRTokenPresentation(
            kind: .identifier,
            placeholder: "<identifier>"
        )
        values[DiffLangLexer.STRING_IDENTIFIER] = ANTLRTokenPresentation(
            kind: .identifier,
            placeholder: "<string identifier>"
        )
        values[DiffLangLexer.INTEGER] = ANTLRTokenPresentation(
            kind: .numberLiteral,
            placeholder: "<integer>"
        )
        values[DiffLangLexer.FLOAT_NUMBER] = ANTLRTokenPresentation(
            kind: .numberLiteral,
            placeholder: "<real number>"
        )
        values[DiffLangLexer.HEX_NUMBER] = ANTLRTokenPresentation(
            kind: .numberLiteral,
            placeholder: "<hexadecimal integer>"
        )
        values[DiffLangLexer.STRING] = ANTLRTokenPresentation(
            kind: .stringLiteral,
            placeholder: "<string>"
        )

        let preferred: [Int: String] = [
            DiffLangLexer.NEQ: "≠",
            DiffLangLexer.LE: "≤",
            DiffLangLexer.GE: "≥",
            DiffLangLexer.MEMBER_OF: "∈",
            DiffLangLexer.TENSOR_PRODUCT: "⊗",
            DiffLangLexer.NABLA: "∇",
            DiffLangLexer.FLAT: "♭",
            DiffLangLexer.SHARP: "♯"
        ]
        for (type, text) in preferred {
            let kind = values[type]?.kind ?? .operatorSymbol
            values[type] = ANTLRTokenPresentation(
                kind: kind,
                preferredText: text
            )
        }

        for type in [DiffLangLexer.LINE_COMMENT, DiffLangLexer.BLOCK_COMMENT] {
            values[type] = ANTLRTokenPresentation(
                kind: .comment,
                offersCompletion: false
            )
        }
        for type in [
            DiffLangLexer.CONTINUATION,
            DiffLangLexer.WHITESPACE,
            DiffLangLexer.EOL
        ] {
            values[type] = ANTLRTokenPresentation(
                kind: .whitespace,
                offersCompletion: false
            )
        }
        for type in [
            DiffLangLexer.CURSOR,
            DiffLangLexer.UNCLOSED_STRING,
            DiffLangLexer.UNCLOSED_BLOCK_COMMENT,
            DiffLangLexer.ERROR_CHARACTER
        ] {
            values[type] = ANTLRTokenPresentation(
                kind: .other,
                offersCompletion: false
            )
        }
        return values
    }()

    static let operators: Set<Int> = [
        DiffLangLexer.PLUS_ASSIGN, DiffLangLexer.MINUS_ASSIGN,
        DiffLangLexer.MUL_ASSIGN, DiffLangLexer.BIT_AND_ASSIGN,
        DiffLangLexer.BIT_OR_ASSIGN, DiffLangLexer.BIT_XOR_ASSIGN,
        DiffLangLexer.LSHIFT_ASSIGN, DiffLangLexer.RSHIFT_ASSIGN,
        DiffLangLexer.ASSIGN, DiffLangLexer.EQEQ, DiffLangLexer.NEQ,
        DiffLangLexer.LE, DiffLangLexer.GE, DiffLangLexer.LT,
        DiffLangLexer.GT, DiffLangLexer.SPACESHIP,
        DiffLangLexer.MEMBER_OF, DiffLangLexer.LSHIFT,
        DiffLangLexer.RSHIFT, DiffLangLexer.ANDAND, DiffLangLexer.OROR,
        DiffLangLexer.XORXOR, DiffLangLexer.INC, DiffLangLexer.DEC,
        DiffLangLexer.TENSOR_PRODUCT, DiffLangLexer.NABLA,
        DiffLangLexer.FLAT, DiffLangLexer.SHARP, DiffLangLexer.PLUS,
        DiffLangLexer.MINUS, DiffLangLexer.STAR, DiffLangLexer.SLASH,
        DiffLangLexer.MOD, DiffLangLexer.POW, DiffLangLexer.BANG,
        DiffLangLexer.BIT_AND, DiffLangLexer.BIT_OR,
        DiffLangLexer.BIT_XOR, DiffLangLexer.BAR_HASH,
        DiffLangLexer.HASH_BAR
    ]

    static let punctuation: Set<Int> = [
        DiffLangLexer.LPAREN, DiffLangLexer.RPAREN,
        DiffLangLexer.LBRACK, DiffLangLexer.RBRACK,
        DiffLangLexer.LBRACE, DiffLangLexer.RBRACE,
        DiffLangLexer.COMMA, DiffLangLexer.COLON,
        DiffLangLexer.SEMI, DiffLangLexer.DOT
    ]
}
