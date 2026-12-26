import DiffLangAuthoringCore
import DiffLangReferenceAdapter
import Foundation
import Testing

@Suite("DiffLang reference authoring adapter")
struct DiffLangReferenceAdapterTests {
  @Test("Importing geometry source creates a runnable manuscript without fence injection")
  func importedGeometrySource() async throws {
    let source = "// embedded ``` marker\nlet value = 6 * 7\nvalue\n"
    let manuscript = GeometrySourceImport.manuscript(from: source)
    let cells = MarkdownAuthoringParser().parse(manuscript).blocks.filter {
      if case .executable(language: "difflang") = $0.kind { return true }; return false
    }
    #expect(cells.count == 1)
    #expect(cells[0].source == source.trimmingCharacters(in: .newlines))
    let result = try await GeometryProgramCellEvaluator().evaluate(
      CellEvaluationRequest(blockID: cells[0].id, language: "difflang", source: cells[0].source))
    #expect(result.textualOutput.contains("value = 42.0"))
  }

  @Test("The authored geometry manuscript dispatches two canonical cells")
  func canonicalManuscript() async throws {
    let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().deletingLastPathComponent()
    let source = try String(contentsOf: root.appendingPathComponent("Examples/FirstGeometryProgram.dlmd"), encoding: .utf8)
    let document = MarkdownAuthoringParser().parse(source)
    let cells = document.blocks.filter {
      if case .executable(language: "difflang") = $0.kind { return true }; return false
    }
    #expect(cells.count == 2)
    var outputs: [String] = []
    for cell in cells {
      let result = try await GeometryProgramCellEvaluator().evaluate(
        CellEvaluationRequest(blockID: cell.id, language: "difflang", source: cell.source))
      outputs.append(result.textualOutput)
    }
    #expect(outputs[0].contains("answer = 32.0"))
    #expect(outputs[1].contains("Plot γ: 17 samples"))
  }

  @Test("Canonical geometry cells execute without parsing the manuscript")
  func canonicalGeometryCell() async throws {
    let result = try await GeometryProgramCellEvaluator().evaluate(
      CellEvaluationRequest(blockID: "canonical-1", language: "difflang", source: """
      manifold M dimension 3
      chart std on M coordinates (x,y,z in (0,∞))
      map f on std = x+y^2+z^3
      let answer = f(1,2,3)
      """))
    #expect(result.textualOutput.contains("answer = 32.0"))
  }

  @Test("A statement cell runs without a program wrapper")
  func statementCell() async throws {
    let result = try await DiffLangCellEvaluator().evaluate(
      CellEvaluationRequest(
        blockID: "cell-1",
        language: "difflang",
        source: "let x = 6 * 7\nprint x"
      ))

    #expect(result.textualOutput == "42")
  }

  @Test("A complete program can define and call a function")
  func completeProgram() async throws {
    let source = """
      function square(x)
          return x * x
      end function

      program main
          print square(9)
      end program
      """
    let result = try await DiffLangCellEvaluator().evaluate(
      CellEvaluationRequest(
        blockID: "cell-2",
        language: "difflang",
        source: source
      ))

    #expect(result.textualOutput == "81")
  }
}

@Suite("DiffLang geometric authoring adapter")
struct GeometricCellEvaluatorTests {
    @Test("A Unicode geometric cell returns inferred Spivak types")
    func unicodeCell() async throws {
        let result = try await GeometricCellEvaluator().evaluate(
            CellEvaluationRequest(
                blockID: "geometry-test",
                language: "geometry",
                source: """
                manifold M dimension n
                point p ∈ M
                metric g on M
                vector X at p
                let X♭ = ♭(g, X)
                """
            )
        )

        #expect(result.textualOutput.contains("X♭: Tensor(0,1) at p ∈ M"))
    }
}
