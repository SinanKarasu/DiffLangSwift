import DiffLangAuthoringCore
import DiffLangJuliaAdapter
import DiffLangSwiftCore
import Foundation
import Testing

@Suite("Julia authoring adapter")
struct DiffLangJuliaAdapterTests {
  private let programSource = """
    function square(x)
        return x * x
    end function

    sub announce(label, value)
        print label, value
    end sub

    program main
        let side = 12
        let area = square(side)
        announce("square(12) =", area)
        print "DiffLang program complete."
    end program
    """

  @Test("Conformal exponent cell executes through JuliaCore")
  func conformalExponent() async throws {
    let evaluator = JuliaCellEvaluator()
    let result = try await evaluator.evaluate(
      CellEvaluationRequest(
        blockID: "conformal-change",
        language: "julia",
        source: "n = 4\nconformal_exponent = 4 / (n - 2)"
      ))

    #expect(result.textualOutput == "2.0")
    #expect(result.mimeType == "text/plain")
  }

  @Test("Swift and Julia execute the same serialized DiffLang IR")
  func crossRuntimeConformance() async throws {
    let parsed = DiffLangDriver().parseSource(
      programSource,
      sourcePath: "Functions.dl"
    )
    let encoded = try JSONEncoder().encode(parsed.executableProgram)
    let program = try JSONDecoder().decode(
      DiffLangProgramIR.self,
      from: encoded
    )

    var swift = DiffLangReferenceInterpreter(program: program)
    let swiftResult = swift.run()
    let juliaResult = try await JuliaProgramExecutor().run(program)

    #expect(swiftResult.status == .completed)
    #expect(juliaResult.runtimeResult.succeeded)
    #expect(
      juliaResult.runtimeResult.textualOutput
        == swiftResult.transcript.trimmingCharacters(in: .newlines)
    )
    #expect(juliaResult.generatedSource.contains("function square(x)"))
    #expect(JuliaProgramLowerer.capabilities == [
      .scalarArithmetic,
      .functions,
      .controlFlow,
    ])
  }

  @Test("Julia lowering preserves declarations and coordinate identity")
  func declarationsAndIdentity() async throws {
    let parsed = DiffLangDriver().parseSource(
      """
      program main
          let I = identity(3)
          var iteration = 0
          iteration += 1
      end program
      """
    )

    let source = try JuliaProgramLowerer().lower(parsed.executableProgram)

    #expect(source.contains("using LinearAlgebra"))
    #expect(source.contains("local I = __difflang_identity(3.0)"))
    #expect(source.contains("local iteration = 0.0"))
    #expect(source.contains("iteration += 1.0"))

    let execution = try await JuliaProgramExecutor().run(
      parsed.executableProgram
    )
    #expect(execution.runtimeResult.succeeded)
  }

  @Test("Julia lowering rejects mutation of a let")
  func immutableBinding() {
    let parsed = DiffLangDriver().parseSource(
      """
      program main
          let I = identity(3)
          I = identity(4)
      end program
      """
    )

    do {
      _ = try JuliaProgramLowerer().lower(parsed.executableProgram)
      Issue.record("Expected immutable binding validation to fail")
    } catch let error as JuliaIRLoweringError {
      #expect(error.message.contains("Cannot assign to immutable let binding 'I'"))
    } catch {
      Issue.record("Unexpected error: \(error)")
    }
  }
}
