import XCTest
@testable import DiffLangSwiftCore

final class DiffLangSyntaxServiceTests: XCTestCase {
    private let service = DiffLangSyntaxService()

    func testGeometricDocumentAcceptsUnicodeAndASCIISpellings() {
        let source = """
        manifold Σ dimension n
        point p ∈ Σ
        metric g on Σ
        vector X at p
        covector α at p
        tensor T type (1,1) at p
        scalar field f on Σ
        let X♭ = ♭(g, X)
        let α♯ = sharp(g, α)
        :type α ⊗ X
        """

        let result = service.assess(source, as: .geometricDocument)

        XCTAssertEqual(result.disposition, .complete, result.diagnostics.description)
    }

    func testBareTypeQueryIsRejectedInFavorOfColonCommand() {
        let result = service.assess(
            "manifold M dimension 3\ntype M",
            as: .geometricDocument
        )

        XCTAssertEqual(result.disposition, .invalid)
    }

    func testExecutableCompatibilityGrammarAcceptsFunctionsAndProgram() {
        let source = """
        function square(x)
            return x * x
        end function

        program main
            let side = 12
            var count = 0
            count += 1
            print square(side)
        end program
        """

        let result = service.assess(source, as: .executableProgram)

        XCTAssertEqual(result.disposition, .complete, result.diagnostics.description)
    }

    func testExecutableKeywordsRemainCaseInsensitive() {
        let result = service.assess(
            "PROGRAM Main\nPRINT 42\nEND PROGRAM",
            as: .executableProgram
        )

        XCTAssertEqual(result.disposition, .complete, result.diagnostics.description)
    }

    func testUnfinishedConstructIsQuietlyClassifiedAsIncomplete() {
        let result = service.assess(
            "tensor R type (1,",
            as: .geometricDocument
        )

        XCTAssertEqual(result.disposition, .incomplete)
        XCTAssertTrue(result.diagnostics.allSatisfy(\.isAtEnd))
    }

    func testUnclosedMultilineCommentIsAnIncompleteEditorState() {
        let result = service.assess(
            "manifold M dimension 4\n/* notes still being typed",
            as: .geometricDocument
        )

        XCTAssertEqual(result.disposition, .incomplete, result.diagnostics.description)
        XCTAssertTrue(result.diagnostics.contains { $0.stage == .lexer })
    }

    func testBadCharacterIsInvalidButDoesNotStopAssessment() {
        let result = service.assess(
            "manifold M dimension 4\n💥",
            as: .geometricDocument
        )

        XCTAssertEqual(result.disposition, .invalid)
        XCTAssertTrue(result.diagnostics.contains { $0.stage == .lexer })
    }

    func testFollowTokensOfferMembershipAfterPointName() {
        let source = "point p "
        let result = service.legalFollowTokens(
            in: source,
            cursorUTF16Offset: source.utf16.count,
            as: .geometricDocument
        )

        let insertions = Set(result.candidates.map(\.insertText))
        XCTAssertTrue(insertions.contains("on"), result.candidates.description)
        XCTAssertTrue(insertions.contains("∈"), result.candidates.description)
    }

    func testFollowTokensOfferIdentifierAfterMembership() {
        let source = "point p ∈ "
        let result = service.legalFollowTokens(
            in: source,
            cursorUTF16Offset: source.utf16.count,
            as: .geometricDocument
        )

        XCTAssertTrue(result.candidates.contains {
            $0.kind == .identifier && $0.displayText == "<identifier>"
        }, result.candidates.description)
    }

    func testCursorOffsetMustLandOnUnicodeScalarBoundary() {
        let source = "𝐀"
        let result = service.legalFollowTokens(
            in: source,
            cursorUTF16Offset: 1,
            as: .expression
        )

        XCTAssertTrue(result.candidates.isEmpty)
        XCTAssertEqual(result.diagnosticsBeforeCursor.first?.stage, .runtime)
    }

    func testTokenizationPreservesHiddenCommentsAndUTF16Spans() {
        let source = "let 𝐀 = 1 // identity-like symbol"
        let result = service.tokenize(source)

        let identifier = result.tokens.first { $0.text == "𝐀" }
        XCTAssertEqual(identifier?.kind, .identifier)
        XCTAssertEqual(identifier?.sourceSpan.scalarOffset, 4)
        XCTAssertEqual(identifier?.sourceSpan.scalarLength, 1)
        XCTAssertEqual(identifier?.sourceSpan.utf16Location, 4)
        XCTAssertEqual(identifier?.sourceSpan.utf16Length, 2)

        let comment = result.tokens.first { $0.kind == .comment }
        XCTAssertEqual(comment?.text, "// identity-like symbol")
        XCTAssertEqual(comment?.channel, 1)
        XCTAssertTrue(result.diagnostics.isEmpty)
    }
}
