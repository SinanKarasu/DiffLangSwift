import DiffLangSwiftCore
import DiffLangSymEngineAdapter
import XCTest

final class SymEngineDifferentiatorTests: XCTestCase {
    private func expression(_ source: String) throws -> SemanticNode {
        guard case .expression(let node) = try GeometryProgramParser().parse(source).statements[0].form else {
            throw ParametricSurfaceError.notASurfaceFormula
        }
        return node
    }

    /// Checks symbolic partials against hand-derived formulas at several points.
    func testPartialsMatchHandDerivedFormulas() throws {
        let cases = [
            ("x^2*y - 3*y", "x", "2*x*y"),
            ("x^2*y - 3*y", "y", "x^2 - 3"),
            ("0.1*x^3", "x", "0.3*x^2"),
            ("sin(x*y)", "x", "y*cos(x*y)"),
            ("tan(x)", "x", "1/cos(x)^2"),
            ("tan(x + π/2)", "x", "1/sin(x)^2"),
            ("exp(-x^2)", "x", "-2*x*exp(-x^2)"),
            ("exp(1)*x", "x", "exp(1)"),
            ("log(x^2 + y^2)", "y", "2*y/(x^2 + y^2)"),
            ("sqrt(x^2 + y^2)", "x", "x/sqrt(x^2 + y^2)"),
            ("abs(x)", "x", "x/abs(x)"),
            ("atan2(y, x)", "x", "-y/(x^2 + y^2)"),
            ("atan2(y, x)", "y", "x/(x^2 + y^2)"),
            ("2^x", "x", "log(2)*2^x"),
            ("x^-1.5", "x", "-1.5*x^-2.5"),
            ("sin(π*x)", "x", "π*cos(π*x)"),
            ("y^2", "x", "0")
        ]
        for (formula, variable, expected) in cases {
            let derivative = try SymEngineDifferentiator()
                .derivative(of: expression(formula), withRespectTo: variable)
            let kernel = try ScalarKernel(outputs: [derivative, expression(expected)], parameters: ["x", "y"])
            for point in [[0.3, 0.7], [1.2, -0.4], [2.5, 1.9]] {
                let values = try XCTUnwrap(kernel.evaluate(point), formula)
                XCTAssertEqual(values[0], values[1], accuracy: 1e-12 * max(1, abs(values[1])), "∂\(formula)/∂\(variable)")
            }
        }
        // Left half-plane: the atan2 form must keep the right quadrant.
        let angle = try SymEngineDifferentiator().derivative(of: expression("atan2(y, x)"), withRespectTo: "y")
        let kernel = try ScalarKernel(outputs: [angle], parameters: ["x", "y"])
        XCTAssertEqual(try XCTUnwrap(kernel.evaluate([-1, 1]))[0], -0.5, accuracy: 1e-12)
        // |x| has no derivative at zero.
        let sign = try SymEngineDifferentiator().derivative(of: expression("abs(x)"), withRespectTo: "x")
        XCTAssertNil(try ScalarKernel(outputs: [sign], parameters: ["x"]).evaluate([0]))
        XCTAssertEqual(try ScalarKernel(outputs: [sign], parameters: ["x"]).evaluate([-3]), [-1])
    }

    func testKeepsUserNamesApartFromSymEngineConstants() throws {
        for name in ["I", "E", "θ", "v0", "zoo"] {
            let derivative = try SymEngineDifferentiator()
                .derivative(of: expression("3*\(name)*x"), withRespectTo: "x")
            let kernel = try ScalarKernel(outputs: [derivative], parameters: [name])
            XCTAssertEqual(kernel.evaluate([2]), [6], name)
        }
    }

    func testExactLiteralsSurvive() throws {
        let derivative = try SymEngineDifferentiator()
            .derivative(of: expression("0.12345678901234567890123*x"), withRespectTo: "x")
        XCTAssertEqual(derivative, .application(SemanticSymbols.arithmeticDivide,
            .literal(.integer("12345678901234567890123")), .literal(.integer("100000000000000000000000"))))
    }

    func testRejectsNonScalarInput() throws {
        for source in ["f(x)", "x < 1", "[x]", "sqrt(-1)*x"] {
            XCTAssertThrowsError(
                try SymEngineDifferentiator().derivative(of: expression(source), withRespectTo: "x"), source)
        }
    }

    func testTorusJacobian() throws {
        let torus = try ParametricSurface(formula: "[(2 + cos(v))*cos(u), (2 + cos(v))*sin(u), sin(v)]")
        let kernel = try torus.jacobianKernel(derivative: SymEngineDifferentiator().derivative(of:withRespectTo:))
        let (u, v) = (0.4, 1.1), ring = 2 + cos(v)
        let expected = [ring*cos(u), ring*sin(u), sin(v), -ring*sin(u), ring*cos(u), 0,
                        -sin(v)*cos(u), -sin(v)*sin(u), cos(v)]
        for (value, target) in zip(try XCTUnwrap(kernel.evaluate([u, v])), expected) {
            XCTAssertEqual(value, target, accuracy: 1e-14)
        }
    }
}
