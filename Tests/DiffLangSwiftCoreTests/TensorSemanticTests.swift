import XCTest
@testable import DiffLangSwiftCore

final class TensorSemanticTests: XCTestCase {
    private let float32 = ScalarDomain.real(precision: .binary32)

    func testCoreCatalogDefinesFirstTensorGradientVocabulary() throws {
        let catalog = try OperatorCatalog.core()

        let expectedSymbols: Set<SymbolID> = [
            SemanticSymbols.arithmeticSubtract,
            SemanticSymbols.arithmeticPower,
            SemanticSymbols.tensorMultiply,
            SemanticSymbols.reductionMean,
            SemanticSymbols.calculusGradient
        ]

        XCTAssertTrue(expectedSymbols.isSubset(of: catalog.symbols))
        XCTAssertEqual(
            catalog.definition(for: SemanticSymbols.calculusGradient)?.arity,
            .exact(2)
        )
        XCTAssertEqual(SemanticSymbols.calculusGradient.version, 1)
    }

    func testLeastSquaresGradientPreservesIntentAndInfersParameterShape() throws {
        let expression = leastSquaresGradient()
        let checker = SemanticTypeChecker(environment: leastSquaresEnvironment())

        let result = try checker.type(of: expression)

        XCTAssertEqual(
            result,
            .tensor(element: float32, shape: [.fixed(2)])
        )

        guard case .application(let symbol, let arguments) = expression else {
            return XCTFail("Expected a retained gradient application")
        }
        XCTAssertEqual(symbol, SemanticSymbols.calculusGradient)
        XCTAssertEqual(arguments.first, .variable("x"))
    }

    func testLeastSquaresGradientRendersWithoutLoweringToAnADCall() throws {
        let rendered = try SemanticTreeWalker(pass: LaTeXRenderingPass())
            .walk(leastSquaresGradient())

        XCTAssertEqual(
            rendered,
            #"\nabla_{x}\, \operatorname{mean}\left(\left(\left(A \, x - b\right)\right)^{2}\right)"#
        )
    }

    func testTensorContractionRejectsMismatchedInnerDimension() throws {
        var environment = leastSquaresEnvironment()
        environment["x"] = .tensor(element: float32, shape: [.fixed(4)])
        let checker = SemanticTypeChecker(environment: environment)

        XCTAssertThrowsError(try checker.type(of: leastSquaresGradient())) { error in
            XCTAssertEqual(
                error as? SemanticTypeError,
                .incompatibleContraction(
                    left: [.fixed(3), .fixed(2)],
                    right: [.fixed(4)]
                )
            )
        }
    }

    func testSymbolicDimensionsFlowThroughLeastSquaresGradient() throws {
        let environment = SemanticTypeEnvironment(
            variables: [
                "A": .tensor(
                    element: float32,
                    shape: [.symbolic("m"), .symbolic("n")]
                ),
                "x": .tensor(
                    element: float32,
                    shape: [.symbolic("n")]
                ),
                "b": .tensor(
                    element: float32,
                    shape: [.symbolic("m")]
                )
            ]
        )

        let result = try SemanticTypeChecker(environment: environment)
            .type(of: leastSquaresGradient())

        XCTAssertEqual(
            result,
            .tensor(element: float32, shape: [.symbolic("n")])
        )
    }

    func testGradientRequiresARealScalarObjective() throws {
        let expression = SemanticNode.application(
            SemanticSymbols.calculusGradient,
            .variable("x"),
            .variable("b")
        )
        let checker = SemanticTypeChecker(environment: leastSquaresEnvironment())

        XCTAssertThrowsError(try checker.type(of: expression)) { error in
            XCTAssertEqual(
                error as? SemanticTypeError,
                .expectedRealScalarObjective(
                    actual: .tensor(element: float32, shape: [.fixed(3)])
                )
            )
        }
    }

    func testSemanticTypesRoundTripThroughJSON() throws {
        let original = SemanticType.function(
            parameters: [
                .tensor(
                    element: float32,
                    shape: [.symbolic("m"), .symbolic("n")]
                )
            ],
            result: .scalar(float32)
        )

        let encoded = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(SemanticType.self, from: encoded)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(original.description, "(Tensor<Float32, [m, n]>) -> Float32")
    }

    func testNegativeTensorDimensionIsRejected() {
        XCTAssertThrowsError(try TensorDimension.validatedFixed(-1)) { error in
            XCTAssertEqual(error as? SemanticTypeError, .invalidDimension(-1))
        }
    }

    private func leastSquaresEnvironment() -> SemanticTypeEnvironment {
        SemanticTypeEnvironment(
            variables: [
                "A": .tensor(
                    element: float32,
                    shape: [.fixed(3), .fixed(2)]
                ),
                "x": .tensor(
                    element: float32,
                    shape: [.fixed(2)]
                ),
                "b": .tensor(
                    element: float32,
                    shape: [.fixed(3)]
                )
            ]
        )
    }

    private func leastSquaresGradient() -> SemanticNode {
        let prediction = SemanticNode.application(
            SemanticSymbols.tensorMultiply,
            .variable("A"),
            .variable("x")
        )
        let residual = SemanticNode.application(
            SemanticSymbols.arithmeticSubtract,
            prediction,
            .variable("b")
        )
        let squaredResidual = SemanticNode.application(
            SemanticSymbols.arithmeticPower,
            residual,
            .integer(2)
        )
        let loss = SemanticNode.application(
            SemanticSymbols.reductionMean,
            squaredResidual
        )
        return SemanticNode.application(
            SemanticSymbols.calculusGradient,
            .variable("x"),
            loss
        )
    }
}
