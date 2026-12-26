import XCTest
@testable import DiffLangSwiftCore

final class GeometryProgramTests: XCTestCase {
    private struct AnswerOperation: GeometryNativeOperation {
        let name = "answer"
        func evaluate(positional: [GeometryValue], named: [String: GeometryValue]) throws -> GeometryValue {
            .real(42)
        }
    }
    private func run(_ source: String) throws -> GeometryExecutionResult {
        try GeometryReferenceRuntime().run(GeometryProgramParser().parse(source))
    }

    func testNotebookChartFunction() throws {
        let result = try run("""
        manifold M dimension 3
        chart std on M coordinates (x, y, z in (0, ∞))
        map f on std = x + y^2 + z^3
        let p = coordinates(std, [1, 2, 3])
        let answer = f(p)
        let answer2 = f(1, 2, 3)
        """)
        XCTAssertEqual(result.bindings["answer"], .real(32))
        XCTAssertEqual(result.bindings["answer2"], .real(32))
    }

    func testMapPointVectorAndPlot() throws {
        let result = try run("""
        let E2 = Euclidean(2)
        let c = cartesian(E2)
        map γ(t: Real) → E2 = coordinates(c, [t, t^2])
        let p = γ(1)
        let v = tangentVector(c, p, [1, 2])
        let q = p + v
        let w = q - p
        let componentsOfQ = components(c, q)
        plot(γ, window = [-1, 1], samples = 3)
        """)
        XCTAssertEqual(result.bindings["w"], result.bindings["v"])
        XCTAssertEqual(result.bindings["componentsOfQ"], .array([.real(2), .real(3)]))
        guard case .plot(let plot) = result.displays.first else { return XCTFail("Missing plot request") }
        XCTAssertEqual(plot.points.count, 3)
        XCTAssertEqual(plot.points.map(\.coordinates), [[-1,1],[0,0],[1,1]])
    }

    func testPrecedenceMultilineAndCapture() throws {
        let result = try run("""
        let a = -2^2
        let b = 2^-3
        let c = 2^3^2
        var scale = 2
        map f(t: Real) -> Real = scale * t
        scale = 3
        let frozen = f(4)
        let list = [
           a,
           b,
           c
        ]
        let selected = list[1]
        let sum = (1 +
          2)
        """)
        XCTAssertEqual(result.bindings["a"], .real(-4))
        XCTAssertEqual(result.bindings["b"], .real(0.125))
        XCTAssertEqual(result.bindings["c"], .real(512))
        XCTAssertEqual(result.bindings["frozen"], .real(8))
        XCTAssertEqual(result.bindings["selected"], .real(0.125))
        XCTAssertEqual(result.bindings["sum"], .real(3))
    }

    func testDomainAndImmutabilityFailures() {
        let setup = "let M = Euclidean(2)\nlet c = cartesian(M)\nlet p = coordinates(c,[1,2])\n"
        for tail in [
            "p = coordinates(c,[2,3])", "let bad = p + p",
            "let bad = p * 2", "let bad = coordinates(c,[1])",
            "let q = coordinates(c,[2,3])\nlet v = tangentVector(c,q,[1,1])\nlet bad = p + v",
            "map f(t: Real) -> M = t\nf(1)",
            "map f(t: Real) -> Real = missing + t",
            "map f(t: Real, t: Real) -> Real = t",
            "var x = 2\nx = p", "let bad = log(-1)",
            "let bad = 1 / 0", "let bad = [1][2]", "let bad = !1",
            "plot(1, window=[0,1])"
        ] {
            XCTAssertThrowsError(try run(setup + tail), tail)
        }
        XCTAssertThrowsError(try run("""
        manifold M dimension 3
        chart c on M coordinates (x,y,z in (0,∞))
        map f on c = x+y+z
        f(0,0,0)
        """))
    }

    func testScopeCaseAndRoundTrip() throws {
        let source = """
        manifold M dimension 1
        chart c on M coordinates (x)
        map f on c = x^2
        let X = 4
        let x = 3
        let value = f(x) + X
        """
        let program = try GeometryProgramParser().parse(source)
        let decoded = try JSONDecoder().decode(GeometryProgram.self, from: JSONEncoder().encode(program))
        XCTAssertEqual(program, decoded)
        let result = try GeometryReferenceRuntime().run(decoded)
        XCTAssertEqual(result.bindings["value"], .real(13))
    }

    func testEditorBoundaryAndLocations() throws {
        let service = DiffLangSyntaxService()
        XCTAssertEqual(service.assess("map γ(t: Real) ->", as: .geometryProgram).disposition, .incomplete)
        XCTAssertEqual(service.assess("# Heading\n```difflang", as: .geometryProgram).disposition, .invalid)
        XCTAssertEqual(service.assess("goto 100", as: .geometryProgram).disposition, .invalid)
        let completion = service.legalFollowTokens(in: "map γ(t:",
            cursorUTF16Offset: "map γ(t:".utf16.count, as: .geometryProgram)
        XCTAssertTrue(completion.candidates.contains { $0.kind == .identifier })
        let program = try GeometryProgramParser().parse("let α = 1\nlet β = α + 2")
        let span = try XCTUnwrap(program.statements[1].sourceMap.span(at: .root))
        XCTAssertEqual(span.start.line, 2)
        XCTAssertEqual(("let α = 1\nlet β = α + 2" as NSString).substring(with: span.utf16Range), "α + 2")
    }

    func testExpressionsLowerToSharedSemanticNodes() throws {
        func lower(_ source: String) throws -> GeometryStatement {
            try XCTUnwrap(GeometryProgramParser().parse(source).statements.first)
        }
        guard case .expression(let node) = try lower("-sin(x)^2 + f(1)").form else { return XCTFail() }
        XCTAssertEqual(node, .application(SemanticSymbols.arithmeticAdd,
            .application(SemanticSymbols.arithmeticNegate,
                .application(SemanticSymbols.arithmeticPower,
                    .application(SemanticSymbols.elementarySine, .variable("x")), .integer(2))),
            .application(SemanticSymbols.geometryApply, .variable("f"), .integer(1))))

        // Named arguments are attributes and keep their own source locations.
        let source = "differential(f, 1, size = h)"
        let statement = try lower(source)
        guard case .expression(.attributed(let call, let attributes)) = statement.form else { return XCTFail() }
        XCTAssertEqual(call, .application(SemanticSymbols.geometryDifferential, .variable("f"), .integer(1)))
        XCTAssertEqual(attributes.map(\.key), [SemanticSymbols.namedArgument("size")])
        XCTAssertEqual(statement.sourceMap.span(at: SemanticNodePath([1]))?.scalarOffset, 26)
        XCTAssertEqual(statement.sourceMap.span(at: SemanticNodePath([0, 1]))?.scalarOffset, 16)

        // Digits beyond binary64 survive; ordinary decimals need no attribute.
        guard case .expression(let short) = try lower("0.10").form,
              case .expression(.attributed(_, let spelling)) = try lower("0.12345678901234567890123").form
        else { return XCTFail() }
        XCTAssertEqual(short, .real(0.1))
        XCTAssertEqual(spelling.first?.value, .string("0.12345678901234567890123"))
    }

    func testRuntimeFailuresPointAtTheFailingOperand() throws {
        XCTAssertThrowsError(try run("let a = 1 +\n  log(-1)")) {
            XCTAssertEqual(($0 as? GeometricDialectError)?.source, SourceLocation(line: 2, column: 3))
        }
        for source in ["map f(sin: Real) -> Real = sin(sin)\nf(1)", "[1](2)", "+true",
                       "map f(t: Real) -> Real = t\nf(1, t = 2)"] {
            XCTAssertThrowsError(try run(source), source)
        }
    }

    func testCurveDerivativesAgainstAnalyticExamples() throws {
        let result = try run("""
        let M = Euclidean(2)
        let c = cartesian(M)
        map parabola(t: Real) -> M = coordinates(c,[t,t^2])
        map circle(t: Real) -> M = coordinates(c,[2*cos(t),2*sin(t)])
        map reversed(t: Real) -> M = coordinates(c,[2*cos(-t),2*sin(-t)])
        let D = differential(parabola,1)
        let s = speed(parabola,1)
        let k = curvature(parabola,1)
        let kc = curvature(circle,0)
        let kr = curvature(reversed,0)
        """)
        guard case .differential(let d) = result.bindings["D"],
              case .real(let speed) = result.bindings["s"],
              case .real(let curvature) = result.bindings["k"],
              case .real(let circle) = result.bindings["kc"],
              case .real(let reversed) = result.bindings["kr"] else { return XCTFail() }
        XCTAssertEqual(d.matrix[0][0], 1, accuracy: 1e-7)
        XCTAssertEqual(d.matrix[1][0], 2, accuracy: 1e-7)
        XCTAssertEqual(speed, sqrt(5), accuracy: 1e-7)
        XCTAssertEqual(curvature, 2/pow(5,1.5), accuracy: 1e-6)
        XCTAssertEqual(circle, 0.5, accuracy: 1e-6)
        XCTAssertEqual(reversed, -0.5, accuracy: 1e-6)
        XCTAssertThrowsError(try run("""
        let M = Euclidean(2)
        let c = cartesian(M)
        map cusp(t: Real) -> M = coordinates(c,[t^2,t^3])
        curvature(cusp,0)
        """))
    }

    func testPointMapsAliasesAndLocalOperationExtension() throws {
        let program = try GeometryProgramParser().parse("""
        let E = Euclidean(2)
        let alias = E
        chart alternate on alias coordinates (u,v)
        let c = cartesian(E)
        map identity(p: E) -> E = p
        map constant() -> Real = answer()
        let p = coordinates(c,[1,2])
        let q = identity(p)
        let n = constant()
        """)
        let result = try GeometryReferenceRuntime(operations: [AnswerOperation()]).run(program)
        XCTAssertEqual(result.bindings["p"], result.bindings["q"])
        XCTAssertEqual(result.bindings["n"], .real(42))
        guard case .chart(let chart) = result.bindings["alternate"] else { return XCTFail() }
        XCTAssertEqual(chart.manifold, "E")
        XCTAssertThrowsError(try GeometryReferenceRuntime(operations: [AnswerOperation(), AnswerOperation()]))
    }

    func testHelixAndChartDomainFailures() throws {
        let result = try run("""
        let E = Euclidean(3)
        let c = cartesian(E)
        map helix(t: Real) -> E = coordinates(c,[cos(t),sin(t),t])
        let k = curvature(helix,0)
        let s = speed(helix,0)
        """)
        guard case .real(let k) = result.bindings["k"],
              case .real(let s) = result.bindings["s"] else { return XCTFail() }
        XCTAssertEqual(k, 0.5, accuracy: 1e-6)
        XCTAssertEqual(s, sqrt(2), accuracy: 1e-7)
        for source in [
            "manifold M dimension 0",
            "manifold M dimension 2\nchart c on M coordinates (x)",
            "manifold M dimension 2\nchart c on M coordinates (x,x)",
            "manifold M dimension 2\nchart c on M coordinates (x in (2,1),y)",
            "chart c on missing coordinates (x)",
            "let a = 1e999",
            "let M = Euclidean(2)\nlet c = cartesian(M)\nmap f(t: Real) -> M = coordinates(c,[t,t])\ndifferential(f,1,step=0)"
        ] { XCTAssertThrowsError(try run(source), source) }
        XCTAssertNoThrow(try run("let M = Euclidean(2)\nlet c = cartesian(M)\nmap f(t: Real) -> M = coordinates(c,[t,t])\ndifferential(f,1,step=0.01)"))
    }
}
