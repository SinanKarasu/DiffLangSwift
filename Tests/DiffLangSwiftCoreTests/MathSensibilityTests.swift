import XCTest
@testable import DiffLangSwiftCore

final class MathSensibilityTests: XCTestCase {
    private let lowerer = DiffLangANTLRSemanticLowerer()

    func testANTLRLoweringMatchesCompatibilityParserForExistingExpressionSlice() throws {
        let source = "sqrt(x ^ 2) == x"

        let antlr = try lowerer.lowerExpression(source).expression
        let compatibility = try SemanticExpressionParser().parse(source)

        XCTAssertEqual(antlr, compatibility)
    }

    func testSourceMapDistinguishesRepeatedUnicodeVariables() throws {
        let lowered = try lowerer.lowerExpression("𝐀 / 𝐀")

        XCTAssertEqual(
            lowered.sourceMap.span(at: SemanticNodePath([0]))?.utf16Range,
            NSRange(location: 0, length: 2)
        )
        XCTAssertEqual(
            lowered.sourceMap.span(at: SemanticNodePath([1]))?.utf16Range,
            NSRange(location: 5, length: 2)
        )
    }

    func testIncompleteANTLRExpressionIsNotLowered() {
        XCTAssertThrowsError(try lowerer.lowerExpression("sqrt(")) { error in
            guard case ANTLRSemanticLoweringError.syntax(let assessment) = error else {
                return XCTFail("Unexpected error: \(error)")
            }
            XCTAssertEqual(assessment.disposition, .incomplete)
        }
    }

    func testSquareRootOfSquareProducesConditionalIdentityDiagnostic() throws {
        let lowered = try lowerer.lowerExpression("sqrt(x ^ 2) == x")
        let report = MathSensibilityAnalyzer(
            typeEnvironment: SemanticTypeEnvironment(variables: ["x": .real])
        ).analyze(lowered)

        XCTAssertEqual(report.inferredType, .boolean)
        XCTAssertTrue(report.diagnostics.contains {
            $0.code == "equivalence.squareRootOfSquare"
                && $0.evidence == .equivalence
                && $0.severity == .warning
        })
        XCTAssertTrue(report.obligations.contains {
            $0.condition == .nonnegative(.variable("x"))
                && $0.state == .unresolved
        })
    }

    func testDeclaredAssumptionDischargesSquareRootIdentityDiagnostic() throws {
        let lowered = try lowerer.lowerExpression("sqrt(x ^ 2) == x")
        let report = MathSensibilityAnalyzer(
            typeEnvironment: SemanticTypeEnvironment(variables: ["x": .real]),
            assumptions: [.nonnegative(.variable("x"))]
        ).analyze(lowered)

        XCTAssertFalse(report.diagnostics.contains {
            $0.code == "equivalence.squareRootOfSquare"
        })
        XCTAssertTrue(report.obligations.contains {
            $0.condition == .nonnegative(.variable("x"))
                && $0.state == .proven
        })
    }

    func testDivisionByZeroIsAnErrorAtTheDivisorRange() throws {
        let lowered = try lowerer.lowerExpression("1 / 0")
        let report = MathSensibilityAnalyzer().analyze(lowered)

        let diagnostic = try XCTUnwrap(report.diagnostics.first {
            $0.code == "domain.divisionByZero"
        })
        XCTAssertEqual(diagnostic.severity, .error)
        XCTAssertEqual(diagnostic.span?.utf16Range, NSRange(location: 4, length: 1))
    }

    func testNonzeroAssumptionDischargesDivisionObligation() throws {
        let lowered = try lowerer.lowerExpression("1 / x")
        let report = MathSensibilityAnalyzer(
            typeEnvironment: SemanticTypeEnvironment(variables: ["x": .integer]),
            assumptions: [.nonzero(.variable("x"))]
        ).analyze(lowered)

        XCTAssertFalse(report.diagnostics.contains {
            $0.code == "domain.nonzeroDivisor"
        })
        XCTAssertTrue(report.obligations.contains {
            $0.condition == .nonzero(.variable("x")) && $0.state == .proven
        })
    }

    func testNegativeSquareRootIsARealDomainError() throws {
        let report = try MathSensibilityAnalyzer().analyzeExpression("sqrt(-1)")

        XCTAssertEqual(report.inferredType, .real)
        XCTAssertTrue(report.diagnostics.contains {
            $0.code == "domain.negativeSquareRootArgument"
                && $0.severity == .error
        })
    }

    func testAnalyticFunctionsPromoteIntegersButAbsoluteValueDoesNot() throws {
        let squareRoot = try MathSensibilityAnalyzer().analyzeExpression("sqrt(4)")
        let logarithm = try MathSensibilityAnalyzer().analyzeExpression("log(1)")
        let absoluteValue = try MathSensibilityAnalyzer().analyzeExpression("abs(-4)")

        XCTAssertEqual(squareRoot.inferredType, .real)
        XCTAssertEqual(logarithm.inferredType, .real)
        XCTAssertEqual(absoluteValue.inferredType, .integer)
    }

    func testTypePassCollectsIndependentErrorsAtTheirOwnRanges() throws {
        let report = try MathSensibilityAnalyzer().analyzeExpression("x + y")
        let errors = report.diagnostics.filter { $0.code == "semantic.type" }

        XCTAssertEqual(errors.count, 2)
        XCTAssertEqual(Set(errors.compactMap { $0.span?.utf16Range.location }), [0, 4])
    }

    func testDimensionalAnalysisRejectsAdditionOfLengthAndTime() throws {
        let lowered = try lowerer.lowerExpression("distance + duration")
        let report = MathSensibilityAnalyzer(
            typeEnvironment: SemanticTypeEnvironment(
                variables: ["distance": .real, "duration": .real]
            ),
            unitEnvironment: SemanticUnitEnvironment(
                variables: [
                    "distance": .base("L"),
                    "duration": .base("T")
                ]
            )
        ).analyze(lowered)

        XCTAssertNil(report.inferredDimension)
        XCTAssertTrue(report.diagnostics.contains {
            $0.code == "units.incompatibleDimensions"
                && $0.evidence == .units
                && $0.severity == .error
        })
    }

    func testDimensionalAnalysisInfersVelocity() throws {
        let lowered = try lowerer.lowerExpression("distance / duration")
        let report = MathSensibilityAnalyzer(
            typeEnvironment: SemanticTypeEnvironment(
                variables: ["distance": .real, "duration": .real]
            ),
            unitEnvironment: SemanticUnitEnvironment(
                variables: [
                    "distance": .base("L"),
                    "duration": .base("T")
                ]
            )
        ).analyze(lowered)

        XCTAssertEqual(
            report.inferredDimension,
            PhysicalDimension(
                powers: [
                    "L": .one,
                    "T": DimensionalExponent(-1)
                ]
            )
        )
        XCTAssertFalse(report.diagnostics.contains { $0.evidence == .units })
    }

    func testLogarithmRejectsDimensionalArgument() throws {
        let lowered = try lowerer.lowerExpression("log(distance)")
        let report = MathSensibilityAnalyzer(
            typeEnvironment: SemanticTypeEnvironment(variables: ["distance": .real]),
            unitEnvironment: SemanticUnitEnvironment(
                variables: ["distance": .base("L")]
            ),
            assumptions: [.positive(.variable("distance"))]
        ).analyze(lowered)

        XCTAssertTrue(report.diagnostics.contains {
            $0.code == "units.logarithmRequiresDimensionlessArgument"
        })
    }

    func testSensibilityReportRoundTripsThroughJSON() throws {
        let report = try MathSensibilityAnalyzer().analyzeExpression("1 / 0")

        let data = try JSONEncoder().encode(report)
        let decoded = try JSONDecoder().decode(MathSensibilityReport.self, from: data)

        XCTAssertEqual(decoded, report)
    }
}
