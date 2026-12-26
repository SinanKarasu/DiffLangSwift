import XCTest
@testable import DiffLangSwiftCore

final class SemanticArchitectureTests: XCTestCase {
    func testExistentialCatalogBuildsExtensionApplication() throws {
        let catalog = try OperatorCatalog.core()

        let node = try catalog.makeApplication(
            of: SemanticSymbols.gizmofy,
            arguments: [.real(3)]
        )

        XCTAssertEqual(
            node,
            .application(
                operator: SemanticSymbols.gizmofy,
                arguments: [.real(3)]
            )
        )
        XCTAssertTrue(catalog.definition(for: SemanticSymbols.gizmofy) is GizmoficationOperator)
    }

    func testOperatorFactoryEnforcesArity() throws {
        let catalog = try OperatorCatalog.core()

        XCTAssertThrowsError(
            try catalog.makeApplication(
                of: SemanticSymbols.gizmofy,
                arguments: [.real(1), .real(2)]
            )
        ) { error in
            XCTAssertEqual(
                error as? SemanticArchitectureError,
                .invalidArity(
                    symbol: SemanticSymbols.gizmofy,
                    expected: .exact(1),
                    actual: 2
                )
            )
        }
    }

    func testSameBridgedTreeSupportsIndependentPasses() throws {
        let parserExpression = Expression.call(
            name: "add",
            args: [
                .numberLiteral(2),
                .call(name: "gizmofy", args: [.numberLiteral(3)])
            ]
        )
        let semanticTree = ParserSemanticBridge().lower(parserExpression)

        let latex = try SemanticTreeWalker(pass: LaTeXRenderingPass())
            .walk(semanticTree)

        let numericRegistry = OperatorRegistry<Double>.numericDefaults {
            $0 * 10
        }
        let value = try SemanticTreeWalker(
            pass: NumericEvaluationPass(operators: numericRegistry)
        ).walk(semanticTree)

        XCTAssertEqual(
            latex,
            #"2 + \operatorname{gizmofy}\left(3\right)"#
        )
        XCTAssertEqual(value, 32)
    }

    func testUnknownOperatorIsPreservedByRendererAndRejectedByEvaluator() throws {
        let node = ParserSemanticBridge().lower(
            Expression.call(name: "geometry.gradient", args: [.numberLiteral(1)])
        )

        let latex = try SemanticTreeWalker(pass: LaTeXRenderingPass())
            .walk(node)
        XCTAssertEqual(latex, #"\operatorname{gradient}\left(1\right)"#)

        let evaluator = SemanticTreeWalker(
            pass: NumericEvaluationPass(
                operators: .numericDefaults { $0 }
            )
        )

        XCTAssertThrowsError(try evaluator.walk(node)) { error in
            XCTAssertEqual(
                error as? SemanticArchitectureError,
                .unhandledOperator(
                    pass: "numeric evaluator",
                    symbol: SymbolID(dictionary: "geometry", name: "gradient")
                )
            )
        }
    }

    func testDriverExposesBridgedSemanticProgram() {
        let result = DiffLangDriver().parseSource(
            """
            program Example
            print gizmofy(3)
            end
            """,
            sourcePath: "example.dl"
        )

        guard case .attributed(let root, let attributes) = result.semanticProgram,
              case .application(let symbol, let modules) = root else {
            return XCTFail("Expected attributed semantic program")
        }

        XCTAssertEqual(symbol, SemanticSymbols.program)
        XCTAssertEqual(modules.count, 1)
        XCTAssertEqual(attributes.first?.key, SemanticSymbols.sourcePath)
    }

    func testSemanticTreeRoundTripsThroughJSON() throws {
        let original = SemanticNode.attributed(
            .application(
                operator: SemanticSymbols.gizmofy,
                arguments: [.variable("x")]
            ),
            attributes: [
                SemanticAttribute(
                    key: SemanticSymbols.sourcePath,
                    value: .string("example.dl")
                )
            ]
        )

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(SemanticNode.self, from: data)

        XCTAssertEqual(decoded, original)
    }

    func testProgramBridgeKeepsUnsupportedParserTextOpaque() {
        let program = ProgramUnit(
            modules: [
                ModuleDecl(
                    kind: .program,
                    name: "Example",
                    parameters: [],
                    body: [.raw("future syntax")]
                )
            ],
            sourcePath: "example.dl"
        )

        let lowered = ParserSemanticBridge().lower(program)

        guard case .attributed(let root, let attributes) = lowered,
              case .application(let symbol, _) = root else {
            return XCTFail("Expected attributed semantic program")
        }

        XCTAssertEqual(symbol, SemanticSymbols.program)
        XCTAssertEqual(attributes.first?.key, SemanticSymbols.sourcePath)
    }
}
