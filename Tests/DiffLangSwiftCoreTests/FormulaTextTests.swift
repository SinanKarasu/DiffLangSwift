import XCTest
@testable import DiffLangSwiftCore

final class FormulaTextTests: XCTestCase {
    private func parse(_ source: String) throws -> SemanticNode {
        guard case .expression(let node) = try GeometryProgramParser().parse(source).statements[0].form else {
            throw ParametricSurfaceError.notASurfaceFormula
        }
        return node
    }

    /// Text must mean the same formula when it is read back.
    func testTextReadsBackAsTheSameFormula() throws {
        for source in ["a*b*cos(b*x)", "a - (b - c)", "a - b - c", "a/(b*c)", "a/b/c", "(a + b)*c", "-x^2", "(-x)^2",
                       "2^3^x", "(2^3)^x", "x^(-a)", "-(a + b)", "a*(-b)", "-(-x)", "atan2(a, b + c)", "1.5*x + 0.00001",
                       "a + b*(c + x)/sqrt(abs(x))", "123456789012345678901234567890*x"] {
            let node = try parse(source)
            let text = try XCTUnwrap(node.formulaText, source)
            let again = try parse(text)
            XCTAssertEqual(again.formulaText, text)
            let names = ["a", "b", "c", "x"], point = [1.3, 0.7, 2.1, 0.4]
            XCTAssertEqual(try ScalarKernel(outputs: [again], parameters: names).evaluate(point),
                           try ScalarKernel(outputs: [node], parameters: names).evaluate(point), "\(source) → \(text)")
        }
    }

    func testUsesOnlyNeededParentheses() throws {
        XCTAssertEqual(try parse("((a*b))*cos((b*x))").formulaText, "a*b*cos(b*x)")
        XCTAssertEqual(SemanticNode.application(SemanticSymbols.arithmeticPower, .integer(-2), .variable("x")).formulaText, "(-2)^x")
        XCTAssertNil(try parse("[a, b]").formulaText)
        XCTAssertNil(try parse("a < b").formulaText)
    }
}
