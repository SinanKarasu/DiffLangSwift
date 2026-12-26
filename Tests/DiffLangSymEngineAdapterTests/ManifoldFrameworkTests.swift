import DiffLangSwiftCore
import DiffLangSymEngineAdapter
import XCTest

final class ManifoldFrameworkTests: XCTestCase {
    private let polarPlane = """
    let E = Euclidean(2)
    let c = cartesian(E)
    open U on c where y ≠ 0 || x < 0
    chart polar on U coordinates (r in (0, ∞), φ in (0, 2*π))
    transition polar → c = [r*cos(φ), r*sin(φ)] inverse [sqrt(x^2 + y^2), π - atan2(y, -x)]

    """
    private let polarOnly = """
    let E = Euclidean(2)
    let c = cartesian(E)
    open U on c where y ≠ 0 || x < 0
    chart polar on U coordinates (r in (0, ∞), φ in (0, 2*π))

    """

    private func run(_ source: String, exact: Bool = true) throws -> [String: GeometryValue] {
        try GeometryReferenceRuntime(symbolics: exact ? SymEngineDifferentiator() : nil)
            .run(GeometryProgramParser().parse(source)).bindings
    }

    private func numbers(_ value: GeometryValue?) throws -> [Double] {
        switch try XCTUnwrap(value) {
        case .real(let number): return [number]
        case .array(let entries): return try entries.flatMap { try numbers($0) }
        case .vector(let vector): return vector.components
        case .point(let point): return point.coordinates
        default: XCTFail("Not numeric"); return []
        }
    }

    private func check(_ bindings: [String: GeometryValue], _ name: String, _ expected: [Double],
                       accuracy: Double = 1e-12, line: UInt = #line) throws {
        let actual = try numbers(bindings[name])
        XCTAssertEqual(actual.count, expected.count, name, line: line)
        for (a, b) in zip(actual, expected) { XCTAssertEqual(a, b, accuracy: accuracy, name, line: line) }
    }

    private func assertFails(_ source: String, mentioning text: String, line: UInt = #line) {
        XCTAssertThrowsError(try run(source), source, line: line) {
            let message = ($0 as? GeometricDialectError)?.message ?? "\($0)"
            XCTAssertTrue(message.contains(text), message, line: line)
        }
    }

    // MARK: Charts

    func testPointsAndVectorsChangeCharts() throws {
        for exact in [true, false] {
            let result = try run(polarPlane + """
            let p = coordinates(polar, [2, 4])
            let there = components(c, p)
            let back = components(polar, convert(c, p))
            let v = components(c, tangentVector(polar, p, [3, 5]))
            let vBack = components(polar, convert(c, tangentVector(polar, p, [3, 5])))
            let length = norm(tangentVector(polar, p, [3, 5]))
            let g = metricMatrix(polar, p)
            """, exact: exact)
            let accuracy = exact ? 1e-12 : 1e-8
            try check(result, "there", [2 * cos(4), 2 * sin(4)])
            try check(result, "back", [2, 4])
            try check(result, "v", [3 * cos(4) - 10 * sin(4), 3 * sin(4) + 10 * cos(4)], accuracy: accuracy)
            try check(result, "vBack", [3, 5], accuracy: accuracy)
            try check(result, "length", [sqrt(9 + 4 * 25)], accuracy: accuracy)
            try check(result, "g", [1, 0, 0, 4], accuracy: accuracy)
        }
    }

    func testFunctionsBelongToTheManifoldNotTheChart() throws {
        let result = try run("""
        let E = Euclidean(2)
        let c = cartesian(E)
        map f on c = x^2 + y^2
        open U on c where y ≠ 0 || x < 0
        chart polar on U coordinates (r in (0, ∞), φ in (0, 2*π))
        transition polar → c = [r*cos(φ), r*sin(φ)] inverse [sqrt(x^2 + y^2), π - atan2(y, -x)]
        let value = f(coordinates(polar, [3, 1]))
        map toAngle(p: U) -> Real = components(polar, p)[1]
        let angle = toAngle(coordinates(c, [0, -1]))
        """)
        try check(result, "value", [9])
        try check(result, "angle", [1.5 * .pi])
    }

    func testRoutesThroughSeveralCharts() throws {
        let result = try run("""
        manifold M dimension 1
        chart a on M coordinates (x)
        chart b on M coordinates (u)
        chart c on M coordinates (w in (0, ∞))
        let k = 2
        transition a → b = [k*x] inverse [u/k]
        transition c → b = [log(w)] inverse [exp(u)]
        let answer = components(c, coordinates(a, [1.5]))
        let back = components(a, coordinates(c, [1]))
        """)
        try check(result, "answer", [exp(3)])
        try check(result, "back", [0])
    }

    func testWrongTransitionsAreRejected() {
        assertFails(polarOnly + "transition polar → c = [r*cos(φ), r*sin(φ)] inverse [sqrt(x^2 + y^2), atan2(y, x)]",
                    mentioning: "does not undo")
        assertFails(polarOnly + "transition polar → c = [r*cos(φ)]", mentioning: "2 coordinates")
        assertFails(polarOnly + "transition polar → c = [log(φ - 3), r]", mentioning: "fails at")
        assertFails(polarOnly + "transition polar → polar = [r, φ]", mentioning: "different charts")
        assertFails(polarPlane + "transition c → polar = [x, y]", mentioning: "already")
        // The image must lie in the open subset, here off the removed half-line.
        assertFails(polarOnly + "transition polar → c = [r, 0]", mentioning: "outside U")
    }

    func testPointsOutsideAChartAreRejected() {
        assertFails(polarPlane + "components(polar, coordinates(c, [1, 0]))", mentioning: "outside U")
        assertFails(polarPlane + "map g(p: U) -> Real = 1\ng(coordinates(c, [1, 0]))", mentioning: "expects U")
        assertFails(polarOnly + "components(c, coordinates(polar, [1, 1]))", mentioning: "No declared transition")
        // Without an inverse only one direction exists.
        assertFails(polarOnly + "transition polar → c = [r*cos(φ), r*sin(φ)]\ncomponents(polar, coordinates(c, [0, 1]))",
                    mentioning: "No declared transition")
        assertFails("manifold M dimension 1\nchart a on M coordinates (x)\nnorm(tangentVector(a, coordinates(a, [1]), [1]))",
                    mentioning: "no metric")
    }

    func testNewKeywordsRemainUsableAsNames() throws {
        let result = try run("let open = 1\nlet where = 2\nvar inverse = 3\ninverse = 4\nlet transition = open + where + inverse")
        try check(result, "transition", [7])
    }

    // MARK: Curves

    /// The acceptance table of the MorphoVu manifold plan.
    func testCurvesMatchTheirClosedForms() throws {
        let result = try run("""
        let E2 = Euclidean(2)
        let E3 = Euclidean(3)
        let c = cartesian(E2)
        let s = cartesian(E3)
        map line(t: Real) -> E2 = coordinates(c, [t, 0])
        map circle(t: Real) -> E2 = coordinates(c, [3*cos(t), 3*sin(t)])
        map reversed(t: Real) -> E2 = circle(-t)
        map uneven(t: Real) -> E2 = circle(t + t^3)
        map parabola(t: Real) -> E2 = coordinates(c, [t, t^2])
        map embed(p: E2) -> E3 = coordinates(s, [components(c, p)[0], components(c, p)[1], 0])
        map lifted(t: Real) -> E3 = embed(circle(t))
        map helix(t: Real) -> E3 = coordinates(s, [3*cos(t), 3*sin(t), 4*t])
        let line1 = [speed(line, 5), curvature(line, 5)]
        let circle1 = [speed(circle, 2), curvature(circle, 2), arcLength(circle, 0, 2*π)]
        let reversed1 = [speed(reversed, 2), curvature(reversed, 2), arcLength(reversed, 0, 2*π)]
        let uneven1 = [speed(uneven, 0.5), curvature(uneven, 0.5), arcLength(uneven, 0, 1)]
        let parabola1 = [speed(parabola, 0.7), curvature(parabola, 0.7), arcLength(parabola, 0, 1)]
        let lifted1 = [speed(lifted, 2), curvature(lifted, 2), torsion(lifted, 2), arcLength(lifted, 0, 2*π)]
        let helix1 = [speed(helix, 2), curvature(helix, 2), torsion(helix, 2)]
        let κ = curvature(parabola)
        let κAt = κ(0.7)
        let accelerationAt = acceleration(circle, 2)
        """)
        try check(result, "line1", [1, 0])
        try check(result, "circle1", [3, 1.0 / 3, 6 * .pi])
        try check(result, "reversed1", [3, -1.0 / 3, 6 * .pi])
        try check(result, "uneven1", [3 * 1.75, 1.0 / 3, 6])
        let speed = sqrt(1 + 4 * 0.49)
        try check(result, "parabola1", [speed, 2 / pow(speed, 3), sqrt(5) / 2 + asinh(2) / 4])
        try check(result, "lifted1", [3, 1.0 / 3, 0, 6 * .pi])
        try check(result, "helix1", [5, 3.0 / 25, 4.0 / 25])
        try check(result, "κAt", [2 / pow(speed, 3)])
        try check(result, "accelerationAt", [-3 * cos(2), -3 * sin(2)])
        guard case .map(let curvature)? = result["κ"] else { return XCTFail("Curvature is not a map") }
        XCTAssertEqual(curvature.body.formulaText, "2/(1 + 4*t^2)^(3/2)")
    }

    func testCurveGeometryDoesNotDependOnTheChart() throws {
        let result = try run(polarPlane + """
        map spiral(t: Real) -> E = coordinates(c, [exp(t/5)*cos(t), exp(t/5)*sin(t)])
        let I = interval(0, 2*π)
        map polarSpiral(t: I) -> E = coordinates(polar, [exp(t/5), t])
        let inPlane = [speed(spiral, 4), curvature(spiral, 4), arcLength(spiral, 0, 2*π)]
        let inPolar = [speed(polarSpiral, 4), curvature(polarSpiral, 4), arcLength(polarSpiral, 0, 2*π)]
        let v = velocity(polarSpiral, 4)
        let straight = dot(velocity(polarSpiral, 4), acceleration(polarSpiral, 4))
        """)
        // r = e^{t/5}: speed r√(1 + 1/25), curvature 1/(r√(1 + 1/25)).
        let speed = exp(0.8) * sqrt(1.04)
        let expected = [speed, 1 / speed, 5 * sqrt(1.04) * (exp(0.4 * .pi) - 1)]
        try check(result, "inPlane", expected)
        try check(result, "inPolar", expected)
        try check(result, "v", [exp(0.8) / 5, 1])
        try check(result, "straight", [speed * speed / 5]) // d/dt(speed²)/2
    }

    func testSingularPointsAreDiagnosed() {
        let setup = "let E = Euclidean(2)\nlet c = cartesian(E)\nmap cusp(t: Real) -> E = coordinates(c, [t^2, t^3])\n"
            + "map cycloid(t: Real) -> E = coordinates(c, [t - sin(t), 1 - cos(t)])\n"
        for call in ["curvature(cusp, 0)", "unitTangent(cusp, 0)", "curvature(cycloid, 2*π)"] {
            assertFails(setup + call, mentioning: "speed is zero")
        }
        assertFails(setup + "let κ = curvature(cusp)\nκ(0)", mentioning: "Division by zero")
        assertFails(setup + "torsion(cusp, 1)", mentioning: "curve in space")
        assertFails(setup + "let I = interval(0, 1)\nmap g(t: I) -> Real = t\ng(1)", mentioning: "expects I")
        assertFails(setup + "let I = interval(0, 1)\nmap g(t: I) -> E = coordinates(c, [t, t])\narcLength(g, 0, 2)",
                    mentioning: "outside the domain")
    }

    func testArcLengthThroughACuspAndCycloidArch() throws {
        let result = try run("""
        let E = Euclidean(2)
        let c = cartesian(E)
        map cusp(t: Real) -> E = coordinates(c, [t^2, t^3])
        map cycloid(t: Real) -> E = coordinates(c, [t - sin(t), 1 - cos(t)])
        let arch = arcLength(cycloid, 0, 2*π)
        let both = arcLength(cusp, -1, 1)
        let backwards = arcLength(cusp, 1, -1)
        """)
        let half = (pow(13, 1.5) - 8) / 27
        try check(result, "arch", [8], accuracy: 1e-8)
        try check(result, "both", [2 * half], accuracy: 1e-8)
        try check(result, "backwards", [-2 * half], accuracy: 1e-8)
    }

    func testSurfacePatchJacobian() throws {
        let result = try run("""
        let E = Euclidean(3)
        let c = cartesian(E)
        map torus(u: Real, v: Real) -> E = coordinates(c, [(2 + cos(v))*cos(u), (2 + cos(v))*sin(u), sin(v)])
        let J = jacobian(torus, [0.4, 1.1])
        """)
        let ring = 2 + cos(1.1)
        try check(result, "J", [-ring * sin(0.4), -sin(1.1) * cos(0.4), ring * cos(0.4), -sin(1.1) * sin(0.4), 0, cos(1.1)])
    }

    func testMethodIsRecordedAndEstimatesRemainAvailable() throws {
        let source = """
        let E = Euclidean(2)
        let c = cartesian(E)
        map γ(t: Real) -> E = coordinates(c, [t, t^2])
        let exact = differential(γ, 1)
        let estimate = differential(γ, 1, step = 0.001)
        """
        let result = try run(source)
        guard case .differential(let exact)? = result["exact"], case .differential(let estimate)? = result["estimate"] else {
            return XCTFail("Missing differentials")
        }
        XCTAssertEqual(exact.method, "symbolic/binary64")
        XCTAssertEqual(exact.matrix, [[1], [2]])
        XCTAssertEqual(estimate.method, "central-difference/binary64")
        guard case .differential(let fallback)? = try run(source, exact: false)["exact"] else { return XCTFail("Missing fallback") }
        XCTAssertEqual(fallback.method, "central-difference/binary64")
        XCTAssertThrowsError(try run("let E = Euclidean(2)\nlet c = cartesian(E)\nmap γ(t: Real) -> E = coordinates(c, [t, t])\narcLength(γ, 0, 1)", exact: false))
    }

    func testExamplesRun() throws {
        let examples = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("../../Examples").standardized
        for name in ["EuclideanMaps", "NotebookChartFunction", "NotebookPolarChart", "GrayCurves"] {
            let source = try String(contentsOf: examples.appendingPathComponent("\(name).dlgeo"), encoding: .utf8)
            XCTAssertNoThrow(try run(source), name)
        }
    }

    // MARK: Families

    private let families = """
    let E = Euclidean(2)
    let c = cartesian(E)
    map ellipse(a: Real, b: Real)(t: Real) → E = coordinates(c, [a*cos(t), b*sin(t)])

    """

    func testGrayPlaneCurves() throws {
        let url = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Examples/GrayPlaneCurves.dlgeo")
        let result = try run(String(contentsOf: url, encoding: .utf8))
        try check(result, "start", [3, 0])
        try check(result, "κEllipse", [3.0 / 4])
        try check(result, "κHyperbola", [-3.0 / 4])
        try check(result, "κSpiral", [1 / (exp(0.4) * sqrt(1.04))])
        try check(result, "κLemniscate", [3.0 / 2])
        try check(result, "κTractrix", [-tan(1)])
        try check(result, "κParabola", [1.0 / 2])
        try check(result, "κCatenary", [-1.0 / 2])
        try check(result, "lengthOfArch", [8], accuracy: 1e-10)
        try check(result, "lengthOfCardioid", [16], accuracy: 1e-10)
        try check(result, "lengthOfAstroid", [6], accuracy: 1e-10)
        try check(result, "lengthOfCatenary", [2 * sinh(1)], accuracy: 1e-10)
        // Independent check of the cissoid's formula against central differences.
        let source = try String(contentsOf: url, encoding: .utf8) + "\nlet estimate = curvature(cissoid(1), 1, step = 0.0005)"
        try check(result, "atOne", numbers(run(source)["estimate"]), accuracy: 1e-5)
    }

    func testFamiliesInsideMapsAndOverPoints() throws {
        let result = try run(families + """
        // The parameters may themselves depend on the variable: this is [2t cos t, t sin t].
        map growing(t: Real) → E = ellipse(2*t, t)(t)
        let v = velocity(growing, 1)
        map nested(a: Real)(b: Real)(t: Real) → E = ellipse(a, b)(t)
        let same = nested(3)(2)(1)
        let direct = ellipse(3, 2)(1)
        map moved(p: E)(t: Real) → E = coordinates(c, [components(c, p)[0] + t, components(c, p)[1] + t^2])
        let κ = curvature(moved(coordinates(c, [5, 7])), 0)
        map scaled(m: Real)(t: Real) → Real = m*t
        let a = 100
        let twice = scaled(-2)
        let value = twice(3)
        """)
        try check(result, "v", [2 * cos(1) - 2 * sin(1), sin(1) + cos(1)])
        try check(result, "same", numbers(result["direct"]), accuracy: 0)
        try check(result, "κ", [2])
        try check(result, "value", [-6])
        XCTAssertEqual(result["twice"]?.summary, "Map scaled(-2) → Real: t ↦ -2*t")
        XCTAssertEqual(result["ellipse"]?.summary, "Family of maps ellipse(a, b)(t) → E")
        guard case .differential(let d)? = try run(families
            + "map growing(t: Real) → E = ellipse(2*t, t)(t)\nlet d = differential(growing, 1)")["d"] else { return XCTFail() }
        XCTAssertEqual(d.method, "symbolic/binary64")
    }

    func testMisusedFamiliesAreExplained() {
        assertFails(families + "curvature(ellipse, 1)", mentioning: "Give its parameters first")
        assertFails(families + "map one(a: Real)(t: Real) → E = ellipse(a, a)(t)\nplot(one, window=[0, 1])", mentioning: "Give its parameters first")
        assertFails(families + "ellipse(1)(2)", mentioning: "argument count")
        assertFails(families + "map f(a: Real)(a: Real) → Real = a", mentioning: "Repeated")
        assertFails(families + "map f(E: Real)(t: Real) → E = coordinates(c, [t, t])", mentioning: "named like a domain")
        assertFails(families + "map f(t: Real) → E = ellipse(1, 2)\nf(1)", mentioning: "does not belong")
        // A family parameter that reuses the name of a built-in function hides it.
        assertFails(families + "map f(sin: Real)(t: Real) → Real = sin(t)\nf(1)(2)", mentioning: "not a map")
        assertFails(families + "map f(sin: Real)(t: Real) → Real = sin(t)\ndifferential(f(1), 2)", mentioning: "not a map")
    }

    func testNewFunctionsAgreeWithTheirDerivatives() throws {
        for (name, x, derivative) in [("sinh", 0.7, cosh(0.7)), ("cosh", 0.7, sinh(0.7)), ("tanh", 0.7, 1 / pow(cosh(0.7), 2)),
                                      ("asin", 0.6, 1.25), ("acos", 0.6, -1.25), ("atan", 0.5, 0.8), ("atan", -300, 1 / 90001),
                                      ("tanh", 300, 0)] {
            let source = "map f(t: Real) → Real = \(name)(t)\n"
            let result = try run(source + "let value = f(\(x))\nlet d = jacobian(f, \(x))")
            try check(result, "d", [derivative])
            // The compiled kernel spells these functions differently from the evaluator.
            guard case .map(let map)? = result["f"] else { return XCTFail() }
            let kernel = try ScalarKernel(outputs: [map.body], parameters: ["t"])
            try check(result, "value", XCTUnwrap(kernel.evaluate([x])), accuracy: 1e-15 * 4)
            XCTAssertEqual(map.body.formulaText, "\(name)(t)")
        }
        assertFails("asin(2)", mentioning: "outside the finite real domain")
        XCTAssertNil(try ScalarKernel(outputs: [.application(SemanticSymbols.elementaryArcSine, .integer(2))], parameters: []).evaluate([]))
    }

    // MARK: Arithmetic hook

    /// Stands in for an exact mode: it knows one fraction.
    private struct Thirds: GeometryArithmetic {
        let base = Binary64Arithmetic()
        func value(ofLiteral literal: SemanticNode) -> GeometryValue? { base.value(ofLiteral: literal) }
        func constant(named name: String) -> GeometryValue? { base.constant(named: name) }
        func apply(_ operation: SymbolID, to operands: [GeometryValue]) throws -> GeometryValue? { try base.apply(operation, to: operands) }
        func formula(of number: GeometryValue) -> SemanticNode? {
            number == .real(1.0 / 3) ? .application(SemanticSymbols.arithmeticDivide, .integer(1), .integer(3)) : base.formula(of: number)
        }
    }

    func testAnotherArithmeticReachesFormulas() throws {
        let program = try GeometryProgramParser().parse(families + """
        let third = 1/3
        map circle(t: Real) → E = ellipse(third, third)(t)
        map parabola(a: Real)(t: Real) → E = coordinates(c, [t, a*t^2])
        map line(m: Real)(t: Real) → Real = m*t
        let l = line(third)
        let κ = curvature(parabola(third))
        """)
        func summary(_ name: String, _ arithmetic: any GeometryArithmetic) throws -> String {
            try GeometryReferenceRuntime(symbolics: SymEngineDifferentiator(), arithmetic: arithmetic).run(program).bindings[name]!.summary
        }
        XCTAssertEqual(try summary("l", Thirds()), "Map line(1/3) → Real: t ↦ 1/3*t")
        let curvature = try summary("κ", Thirds())
        XCTAssertTrue(curvature.contains("4/9") && !curvature.contains("."), curvature)
        XCTAssertTrue(try summary("l", Binary64Arithmetic()).contains("0.3333333333333333"))
    }
}
