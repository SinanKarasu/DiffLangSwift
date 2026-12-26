import DiffLangWorkbenchPlugin
import LanguageWorkbenchCore
import Testing

@Suite
struct DiffLangWorkbenchPluginTests {
    @Test func canonicalGeometryPluginRunsAndReportsValues() async {
        let plugin = GeometryLanguagePlugin()
        let analysis = await plugin.analyze(source: GeometryLanguagePlugin.sampleProgram)
        #expect(analysis.diagnostics.isEmpty)
        #expect(analysis.symbols.contains { $0.name == "γ" && $0.kind == .function })
        let result = await plugin.run(WorkbenchRunRequest(source: GeometryLanguagePlugin.sampleProgram))
        #expect(result.status == .completed)
        #expect(result.transcript.contains("Plot γ: 17 samples"))
        #expect(result.variables["p"]?.description.contains("Point on E2") == true)
        let invalid = await plugin.run(WorkbenchRunRequest(source: "let p = missing"))
        #expect(invalid.status == .failed)
        #expect(invalid.diagnostics.first?.source.line == 1)
    }

    @Test func sampleRunsAFunctionAndSubroutineInsideTheRuntime() async {
        let plugin = DiffLangLanguagePlugin()
        let result = await plugin.run(WorkbenchRunRequest(
            source: DiffLangLanguagePlugin.sampleProgram,
            sourceName: "Functions.dl"
        ))

        #expect(result.status == .completed)
        #expect(result.transcript == "square(12) = 144\nDiffLang program complete.\n")
        #expect(result.variables["side"] == .number(12))
        #expect(result.variables["area"] == .number(144))
        #expect(result.events.contains {
            $0.kind == .moduleEntered && $0.module == "square"
        })
        #expect(result.events.contains {
            $0.kind == .moduleEntered && $0.module == "announce"
        })
    }

    @Test func expressionsUsePrecedenceParenthesesAndBuiltins() async {
        let source = """
        function hypotenuse(a, b)
            return sqrt(a * a + b * b)
        end function

        program main
            let result = hypotenuse(3, 4)
            let adjusted = (result + 1) * 2
            print result, adjusted
        end program
        """

        let result = await DiffLangLanguagePlugin().run(
            WorkbenchRunRequest(source: source)
        )

        #expect(result.status == .completed)
        #expect(result.transcript == "5 12\n")
        #expect(result.variables["result"] == .number(5))
        #expect(result.variables["adjusted"] == .number(12))
    }

    @Test func runtimeFailuresRetainTheSourceLine() async {
        let source = """
        program main
            missing(1)
        end program
        """

        let result = await DiffLangLanguagePlugin().run(
            WorkbenchRunRequest(source: source)
        )

        #expect(result.status == .failed)
        #expect(result.diagnostics.count == 1)
        #expect(result.diagnostics[0].source.line == 2)
        #expect(result.diagnostics[0].message.contains("Unknown function"))
    }

    @Test func analysisFindsModulesAndRejectsDuplicateNames() async {
        let source = """
        function same(x)
            return x
        end function
        sub same(x)
            print x
        end sub
        program main
            same(1)
        end program
        """

        let result = await DiffLangLanguagePlugin().analyze(source: source)

        #expect(result.symbols.map(\.name) == ["same", "same", "main"])
        #expect(result.diagnostics.contains { $0.message.contains("Duplicate module") })
    }
}
