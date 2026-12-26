import XCTest
@testable import DiffLangSwiftCore

final class ExecutableIRTests: XCTestCase {
    private let source = """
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

    func testExecutableIRRoundTripsThroughJSON() throws {
        let parsed = DiffLangParserEngine().parse(
            source: source,
            sourcePath: "Functions.dl"
        )
        let original = ParserExecutableBridge().lower(parsed)

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(DiffLangProgramIR.self, from: data)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.formatVersion, 2)
        XCTAssertEqual(decoded.sourceName, "Functions.dl")
    }

    func testReferenceInterpreterRunsLoweredFunctionsAndSubroutines() {
        let parsed = DiffLangDriver().parseSource(source, sourcePath: "Functions.dl")
        var interpreter = DiffLangReferenceInterpreter(
            program: parsed.executableProgram
        )

        let result = interpreter.run()

        XCTAssertEqual(result.status, .completed)
        XCTAssertEqual(
            result.transcript,
            "square(12) = 144\nDiffLang program complete.\n"
        )
        XCTAssertEqual(result.variables["side"], .real(12))
        XCTAssertEqual(result.variables["area"], .real(144))
        XCTAssertTrue(
            DiffLangReferenceInterpreter.descriptor.capabilities.contains(
                .cooperativeCancellation
            )
        )
    }

    func testExpressionParserLowersPrecedenceToSemanticOperators() throws {
        let expression = try SemanticExpressionParser().parse("2 + 3 * 4")

        XCTAssertEqual(
            expression,
            .application(
                SemanticSymbols.arithmeticAdd,
                .integer(2),
                .application(
                    SemanticSymbols.arithmeticMultiply,
                    .integer(3),
                    .integer(4)
                )
            )
        )

        let power = try SemanticExpressionParser().parse("x ^ 2")
        let environment = SemanticTypeEnvironment(
            variables: ["x": .float64]
        )
        XCTAssertEqual(
            try SemanticTypeChecker(environment: environment).type(of: power),
            .float64
        )
    }

    func testReferenceInterpreterEvaluatesTensorGradient() throws {
        let x = SemanticNode.denseTensor(shape: [2], elements: [1, 2])
        let objective = SemanticNode.application(
            SemanticSymbols.reductionMean,
            .application(
                SemanticSymbols.arithmeticPower,
                .variable("x"),
                .integer(2)
            )
        )
        let gradient = SemanticNode.application(
            SemanticSymbols.calculusGradient,
            .variable("x"),
            objective
        )
        let program = DiffLangProgramIR(
            sourceName: "Gradient.dlir.json",
            modules: [
                DiffLangModuleIR(
                    kind: .program,
                    name: "main",
                    body: [
                        .binding(
                            name: "x",
                            mutability: .immutable,
                            value: x,
                            source: SourceLocation(line: 1, column: 1)
                        ),
                        .binding(
                            name: "g",
                            mutability: .immutable,
                            value: gradient,
                            source: SourceLocation(line: 2, column: 1)
                        )
                    ]
                )
            ]
        )
        var interpreter = DiffLangReferenceInterpreter(program: program)

        let result = interpreter.run()

        XCTAssertEqual(result.status, .completed)
        guard case .tensor(let value) = result.variables["g"] else {
            return XCTFail("Expected a tensor gradient")
        }
        XCTAssertEqual(value.shape, [2])
        XCTAssertEqual(value.elements[0], 1, accuracy: 1e-5)
        XCTAssertEqual(value.elements[1], 2, accuracy: 1e-5)

        let environment = SemanticTypeEnvironment(
            variables: [
                "x": .tensor(
                    element: .real(precision: .binary64),
                    shape: [.fixed(2)]
                )
            ]
        )
        XCTAssertEqual(
            try SemanticTypeChecker(environment: environment).type(of: gradient),
            .tensor(
                element: .real(precision: .binary64),
                shape: [.fixed(2)]
            )
        )
    }

    func testReferenceInterpreterContractsDenseTensors() throws {
        let matrix = SemanticNode.denseTensor(
            shape: [2, 2],
            elements: [1, 2, 3, 4]
        )
        let vector = SemanticNode.denseTensor(shape: [2], elements: [5, 6])
        let product = SemanticNode.application(
            SemanticSymbols.tensorMultiply,
            matrix,
            vector
        )
        let program = DiffLangProgramIR(
            modules: [
                DiffLangModuleIR(
                    kind: .program,
                    name: "main",
                    body: [
                        .binding(
                            name: "product",
                            mutability: .immutable,
                            value: product,
                            source: .unknown
                        )
                    ]
                )
            ]
        )
        var interpreter = DiffLangReferenceInterpreter(program: program)

        let result = interpreter.run()

        XCTAssertEqual(
            result.variables["product"],
            .tensor(try DiffLangTensorValue(shape: [2], elements: [17, 39]))
        )
    }

    func testVarMayBeReassigned() {
        let source = """
        program main
            var counter = 1
            counter += 2
        end program
        """
        let parsed = DiffLangDriver().parseSource(source)
        var interpreter = DiffLangReferenceInterpreter(
            program: parsed.executableProgram
        )

        let result = interpreter.run()

        XCTAssertEqual(result.status, .completed)
        XCTAssertEqual(result.variables["counter"], .real(3))
    }

    func testLetMayNotBeReassigned() {
        let source = """
        program main
            let answer = 3
            answer = 4
        end program
        """
        let parsed = DiffLangDriver().parseSource(source)
        var interpreter = DiffLangReferenceInterpreter(
            program: parsed.executableProgram
        )

        let result = interpreter.run()

        XCTAssertEqual(result.status, .failed)
        XCTAssertTrue(
            result.diagnostics.first?.message.contains(
                "Cannot assign to immutable let binding 'answer'"
            ) == true
        )
    }

    func testAssignmentRequiresPriorVarDeclaration() {
        let source = """
        program main
            value = 1
        end program
        """
        let parsed = DiffLangDriver().parseSource(source)
        var interpreter = DiffLangReferenceInterpreter(
            program: parsed.executableProgram
        )

        let result = interpreter.run()

        XCTAssertEqual(result.status, .failed)
        XCTAssertTrue(
            result.diagnostics.first?.message.contains("requires a prior 'var") == true
        )
    }

    func testIdentityMatrixIsAnImmutableBinding() throws {
        let source = """
        program main
            let I = identity(3)
            print I
        end program
        """
        let parsed = DiffLangDriver().parseSource(source)
        var interpreter = DiffLangReferenceInterpreter(
            program: parsed.executableProgram
        )

        let result = interpreter.run()

        XCTAssertEqual(result.status, .completed)
        XCTAssertEqual(
            result.variables["I"],
            .tensor(try DiffLangTensorValue(
                shape: [3, 3],
                elements: [1, 0, 0, 0, 1, 0, 0, 0, 1]
            ))
        )
    }
}
