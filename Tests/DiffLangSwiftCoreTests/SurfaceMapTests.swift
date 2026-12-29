import XCTest
@testable import DiffLangSwiftCore

final class SurfaceMapTests: XCTestCase {
    private let space = """
    let E3 = Euclidean(3)
    let space = cartesian(E3)
    manifold S dimension 2
    chart uv on S coordinates (u in (0, 2*π), v in (-1, 1))

    """

    private func run(_ source: String) throws -> GeometryExecutionResult {
        try GeometryReferenceRuntime().run(GeometryProgramParser().parse(space + source))
    }

    func testMapOnAChartTakesPointsAndKeepsItsRanges() throws {
        let result = try run("""
        map F on uv → E3 = coordinates(space, [cos(u), sin(u), v])
        let q = F(coordinates(uv, [π, 0.5]))
        """)
        guard case .point(let q) = result.bindings["q"] else { return XCTFail("F(p) must be a point") }
        XCTAssertEqual(q.manifold, "E3")
        for (a, b) in zip(q.coordinates, [-1, 0, 0.5]) { XCTAssertEqual(a, b, accuracy: 1e-15) }

        let surface = try ParametricSurface(map: "F", in: result)
        XCTAssertEqual(surface.parameters, ["u", "v"])
        XCTAssertEqual(surface.coordinates[0].upperBound, 2 * .pi)
        XCTAssertEqual(surface.components.map(\.formulaText), ["cos(u)", "sin(u)", "v"])
    }

    func testMapsAndTransitionsItUsesAreSubstituted() throws {
        let result = try run("""
        chart st on S coordinates (s in (0, π), t in (-2, 2))
        transition st → uv = [2*s, t/2] inverse [u/2, 2*v]
        map h on uv = u*v
        map F on st → E3 = coordinates(space, [s, t, h(coordinates(st, [s, t]))])
        """)
        let surface = try ParametricSurface(map: "F", in: result)
        XCTAssertEqual(surface.parameters, ["s", "t"])
        XCTAssertEqual(surface.components[2].formulaText, "2*s*(t/2)")
    }

    func testOtherMapsAreRefused() throws {
        for source in ["map F on uv = u", "map F(t: Real) → E3 = coordinates(space, [t, t, t])",
                       "let P = Euclidean(2)\nlet c = cartesian(P)\nmap F on uv → P = coordinates(c, [u, v])", "let F = 1"] {
            XCTAssertThrowsError(try ParametricSurface(map: "F", in: run(source)), source) {
                XCTAssertEqual($0 as? ParametricSurfaceError, .notASurfaceMap("F"))
            }
        }
        XCTAssertThrowsError(try run("map F on uv → E3 = u\nlet q = F(1, 0)"))
        XCTAssertThrowsError(try run("map F on uv → Nowhere = u"))
    }
}
