import XCTest
@testable import DiffLangSwiftCore

final class ScalarKernelTests: XCTestCase {
    private func expression(_ source: String) throws -> SemanticNode {
        guard case .expression(let node) = try GeometryProgramParser().parse(source).statements[0].form else {
            throw ParametricSurfaceError.notASurfaceFormula
        }
        return node
    }

    /// The kernel must agree with the reference evaluator on values and on where
    /// an expression is undefined.
    func testMatchesReferenceEvaluatorIncludingDomainFailures() throws {
        let formulas = [
            "x + y*2 - x/y", "-x^2 + 2^-y", "sin(x)*cos(y) + tan(x/3)", "sqrt(x) + log(y)",
            "exp(-x*x) + abs(y)", "atan2(y, x)", "+x^3 - π*y", "1/log(x)", "2^3^y", "0*(1/x)"
        ]
        let samples = [-2.0, -0.5, 0, 0.25, 1, 3]
        for formula in formulas {
            let kernel = try ScalarKernel(outputs: [expression(formula)], parameters: ["x", "y"])
            let program = try GeometryProgramParser().parse("map f(x: Real, y: Real) -> Real = \(formula)\n")
            for x in samples {
                for y in samples {
                    let call = GeometryProgram(formatVersion: program.formatVersion, statements: program.statements
                        + (try GeometryProgramParser().parse("f(\(x), \(y))").statements))
                    let expected = try? GeometryReferenceRuntime().run(call).displays[0]
                    XCTAssertEqual(kernel.evaluate([x, y]).map { .real($0[0]) }, expected, "\(formula) at \(x), \(y)")
                }
            }
        }
    }

    func testSharesSubexpressionsAcrossOutputs() throws {
        let node = try expression("sin(x*y)")
        let one = try ScalarKernel(outputs: [node], parameters: ["x", "y"])
        let three = try ScalarKernel(outputs: [node, node, expression("x*y")], parameters: ["x", "y"])
        XCTAssertEqual(one.instructionCount, 4)
        XCTAssertEqual(three.instructionCount, 4)
        XCTAssertEqual(three.evaluate([1, 2]), [sin(2), sin(2), 2])
    }

    func testRejectsWhatItCannotCompute() throws {
        XCTAssertThrowsError(try ScalarKernel(outputs: [expression("x + q")], parameters: ["x"])) {
            XCTAssertEqual($0 as? SemanticArchitectureError, .unknownVariable("q"))
        }
        for source in ["f(x)", "x < 1", "true", "[x]", "sin(x, x)", "sin(x, step = 1)"] {
            XCTAssertThrowsError(try ScalarKernel(outputs: [expression(source)], parameters: ["x"]), source)
        }
    }

    func testSurfaceFormulaForms() throws {
        XCTAssertEqual(try ParametricSurface(formula: "x*y").parameters, ["x", "y"])
        XCTAssertEqual(try ParametricSurface(formula: "[u, v, u*v]").components.count, 3)
        for source in ["[u, v]", "let a = 1", "x\ny", ""] {
            XCTAssertThrowsError(try ParametricSurface(formula: source), source)
        }
    }
}
