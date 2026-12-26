import XCTest
@testable import DiffLangAuthoringCore

final class AuthoringCoreTests: XCTestCase {
    func testParserClassifiesDocumentBlocks() {
        let source = #"""
        # Geometry

        Inline $x^2$.

        $$
        \operatorname{Ric}(g) = \lambda g
        $$

        ```julia
        2 + 2
        ```
        """#

        let document = MarkdownAuthoringParser().parse(source)

        XCTAssertEqual(document.blocks.count, 4)
        XCTAssertEqual(document.blocks[0].kind, .markdown)
        XCTAssertEqual(document.blocks[1].kind, .markdown)
        XCTAssertEqual(document.blocks[2].kind, .displayMath)
        XCTAssertEqual(document.blocks[3].kind, .executable(language: "julia"))
        XCTAssertEqual(
            document.blocks[2].source,
            #"\operatorname{Ric}(g) = \lambda g"#
        )
        XCTAssertEqual(document.blocks[3].source, "2 + 2")
        XCTAssertEqual(
            document.blocks.map(\.sourceRange.lowerBound.line),
            [1, 3, 5, 9]
        )
    }

    func testStableIDsDoNotDependOnBlocksBeforeThem() {
        let parser = MarkdownAuthoringParser()
        let original = parser.parse(
            """
            First paragraph.

            Second paragraph.
            """
        )
        let inserted = parser.parse(
            """
            New paragraph.

            First paragraph.

            Second paragraph.
            """
        )

        XCTAssertEqual(original.blocks[0].id, inserted.blocks[1].id)
        XCTAssertEqual(original.blocks[1].id, inserted.blocks[2].id)
    }

    func testRendererEmitsKaTeXPlaceholdersAndExecutableCells() {
        let document = MarkdownAuthoringParser().parse(
            #"""
            Inline $x < y$.

            $$
            x^2 + y^2
            $$

            ```difflang
            manifold M dimension 4
            ```
            """#
        )

        let blocks = AuthoringDocumentRenderer().render(document)

        XCTAssertTrue(blocks[0].html.contains("class=\"math-inline\""))
        XCTAssertTrue(blocks[0].html.contains("data-tex=\"x &lt; y\""))
        XCTAssertTrue(blocks[1].html.contains("class=\"math-display\""))
        XCTAssertTrue(blocks[2].html.contains("class=\"code-cell\""))
        XCTAssertTrue(blocks[2].html.contains("manifold M dimension 4"))
    }

    func testMalformedMathIsPreservedForKaTeXDiagnostics() throws {
        let document = MarkdownAuthoringParser().parse(
            #"The unfinished expression is $\frac{x^2 + 1}$."#
        )

        let block = try XCTUnwrap(
            AuthoringDocumentRenderer().render(document).first
        )
        XCTAssertTrue(block.html.contains(#"data-tex="\frac{x^2 + 1}""#))
    }

    func testExplicitInlineMathSurvivesMarkdownEscaping() throws {
        let document = MarkdownAuthoringParser().parse(
            #"The metric is \(g_u = u^{4/(n-2)}g\)."#
        )

        let block = try XCTUnwrap(
            AuthoringDocumentRenderer().render(document).first
        )
        XCTAssertTrue(block.html.contains("class=\"math-inline\""))
        XCTAssertTrue(
            block.html.contains(#"data-tex="g_u = u^{4/(n-2)}g""#)
        )
    }

    func testCurrencyIsNotTreatedAsInlineMath() throws {
        let document = MarkdownAuthoringParser().parse(
            "The copies cost $20 and $30 respectively."
        )

        let block = try XCTUnwrap(
            AuthoringDocumentRenderer().render(document).first
        )
        XCTAssertFalse(block.html.contains("class=\"math-inline\""))
        XCTAssertTrue(block.html.contains("$20 and $30"))
    }

    func testLaTeXExporterProducesInputFragmentWithoutPreamble() {
        let source = #"""
        # Geometry & Analysis

        Let \(g_u = u^{4/(n-2)}g\), with **positive** \(u\).

        \[
        L_g u = R_{g_u}u^{\frac{n+2}{n-2}}
        \]

        - First observation
        - Second observation
        """#

        let output = LaTeXDocumentExporter().export(source)

        XCTAssertTrue(output.contains(#"\section{Geometry \& Analysis}"#))
        XCTAssertTrue(
            output.contains(#"\(g_u = u^{4/(n-2)}g\)"#)
        )
        XCTAssertTrue(output.contains(#"\textbf{positive}"#))
        XCTAssertTrue(
            output.contains(
                "\\[\nL_g u = R_{g_u}u^{\\frac{n+2}{n-2}}\n\\]"
            )
        )
        XCTAssertTrue(output.contains(#"\begin{itemize}"#))
        XCTAssertFalse(output.contains(#"\documentclass"#))
        XCTAssertFalse(output.contains(#"\begin{document}"#))
    }

    func testLaTeXExporterNormalizesDollarMath() {
        let source = "Inline $x+y$.\n\n$$\nx^2+y^2\n$$"
        let output = LaTeXDocumentExporter().export(source)

        XCTAssertTrue(output.contains(#"Inline \(x+y\)."#))
        XCTAssertTrue(output.contains("\\[\nx^2+y^2\n\\]"))
        XCTAssertFalse(output.contains("$$"))
    }

    func testUntrustedHTMLIsEscaped() {
        let document = MarkdownAuthoringParser().parse(
            #"<script>alert("no")</script>"#
        )

        let block = try? XCTUnwrap(
            AuthoringDocumentRenderer().render(document).first
        )
        XCTAssertFalse(block?.html.contains("<script>") == true)
        XCTAssertTrue(block?.html.contains("&lt;script&gt;") == true)
    }

    func testRendererRegistryCanOverrideAnExistingBlockKind() {
        struct TestRenderer: AuthoringBlockRenderer {
            func accepts(_ kind: AuthoringBlockKind) -> Bool {
                kind == .displayMath
            }

            func render(
                _ block: AuthoringBlock,
                context: AuthoringBlockRenderContext
            ) -> String {
                "<test-math>\(block.source)</test-math>"
            }
        }

        var registry = AuthoringRendererRegistry.standard()
        registry.register(TestRenderer())
        let document = MarkdownAuthoringParser().parse("$$\nx+y\n$$")
        let rendered = AuthoringDocumentRenderer(registry: registry)
            .render(document)

        XCTAssertEqual(rendered.first?.html, "<test-math>x+y</test-math>")
    }

    func testCellEvaluatorRegistryStoresExistentialEvaluators() async throws {
        struct TestEvaluator: CellEvaluator {
            let language = "julia"

            func evaluate(
                _ request: CellEvaluationRequest
            ) async throws -> CellEvaluationResult {
                CellEvaluationResult(textualOutput: "4")
            }
        }

        let registry = CellEvaluatorRegistry(evaluators: [TestEvaluator()])
        let evaluator = try XCTUnwrap(registry.evaluator(for: "JULIA"))
        let result = try await evaluator.evaluate(
            CellEvaluationRequest(
                blockID: "cell-1",
                language: "julia",
                source: "2 + 2"
            )
        )

        XCTAssertEqual(result.textualOutput, "4")
    }
}
