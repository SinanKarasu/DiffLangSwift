import XCTest
@testable import DiffLangSwiftCore

final class ManifoldChartTests: XCTestCase {
    func testNotebookFoundationAndRoundTrip() throws {
        let source = """
        manifold M dimension 3
        chart std on M coordinates (x, y, z in (0, ∞))
        chart χ on M coordinates (r in (0, infinity), φ in (0, 6.28), t)
        """
        let document = try ManifoldChartParser().parse(source)
        XCTAssertEqual(document.manifolds.first?.dimension, .fixed(3))
        XCTAssertEqual(document.charts.count, 2)
        XCTAssertEqual(document.charts[0].coordinates[2].lowerBound, 0)
        XCTAssertNil(document.charts[0].coordinates[2].upperBound)
        XCTAssertEqual(document.charts[1].coordinates[1].name, "φ")
        XCTAssertEqual(document.charts[1].source.line, 3)
        XCTAssertEqual(try JSONDecoder().decode(ManifoldChartDocument.self,
            from: JSONEncoder().encode(document)), document)
    }

    func testInvalidDeclarations() {
        for source in [
            "chart std on M coordinates (x)",
            "manifold M dimension 3\nchart std on M coordinates (x,y)",
            "manifold M dimension 2\nchart std on M coordinates (x,x)",
            "manifold M dimension 1\nchart std on M coordinates (x in (2,1))",
            "manifold M dimension 1\nchart std on M coordinates (x in (∞,∞))",
            "manifold M dimension 1\nchart M on M coordinates (x)",
            "manifold M dimension 0"
        ] {
            XCTAssertThrowsError(try ManifoldChartParser().parse(source), source)
        }
    }

    func testEditorIncompleteChartAndComment() {
        let result = DiffLangSyntaxService().assess(
            "manifold M dimension 3\nchart std on M coordinates (x, y,",
            as: .geometricDocument)
        XCTAssertEqual(result.disposition, .incomplete)
        XCTAssertThrowsError(try ManifoldChartParser().parse(
            "manifold M dimension 3\n/* unfinished"))
    }
}
