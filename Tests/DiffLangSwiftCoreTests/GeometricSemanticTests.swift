import XCTest
@testable import DiffLangSwiftCore

final class GeometricSemanticTests: XCTestCase {
    private let dimension = TensorDimension.symbolic("n")

    func testUnicodeAndASCIINotationLowerToTheSameSemanticOperators() throws {
        let parser = SemanticExpressionParser()

        XCTAssertEqual(
            try parser.parse("α ⊗ X"),
            try parser.parse("tensorProduct(α, X)")
        )
        XCTAssertEqual(
            try parser.parse("♭(g, X)"),
            try parser.parse("flat(g, X)")
        )
        XCTAssertEqual(
            try parser.parse("♯(g, α)"),
            try parser.parse("sharp(g, α)")
        )
        XCTAssertEqual(
            try parser.parse("∇(g, f, p)"),
            try parser.parse("geometricGradient(g, f, p)")
        )

        let catalog = try OperatorCatalog.core()
        XCTAssertEqual(
            catalog.symbol(forNotation: "⊗"),
            SemanticSymbols.geometryTensorProduct
        )
        XCTAssertEqual(
            catalog.symbol(forNotation: "flat"),
            SemanticSymbols.geometryFlat
        )

        XCTAssertEqual(
            try SemanticTreeWalker(pass: LaTeXRenderingPass()).walk(
                parser.parse("∇(g, f, p)")
            ),
            #"\left.\operatorname{grad}_{g}f\right|_{p}"#
        )
        XCTAssertEqual(
            try SemanticTreeWalker(pass: LaTeXRenderingPass()).walk(
                parser.parse("α ⊗ X")
            ),
            #"α \otimes X"#
        )
    }

    func testTensorProductContractionAndPairingPreserveGeometry() throws {
        let checker = SemanticTypeChecker(environment: environment())
        let product = SemanticNode.application(
            SemanticSymbols.geometryTensorProduct,
            .variable("α"),
            .variable("X")
        )
        let productType = try checker.type(of: product)

        XCTAssertEqual(
            productType,
            geometricType([.covariant, .contravariant], at: "p")
        )

        let contraction = SemanticNode.application(
            SemanticSymbols.geometryContraction,
            product,
            .integer(0),
            .integer(1)
        )
        XCTAssertEqual(
            try checker.type(of: contraction),
            geometricType([], at: "p")
        )

        let pairing = SemanticNode.application(
            SemanticSymbols.geometryPairing,
            .variable("α"),
            .variable("X")
        )
        XCTAssertEqual(
            try checker.type(of: pairing),
            geometricType([], at: "p")
        )

        var scaledEnvironment = environment()
        scaledEnvironment["a"] = .float64
        let scaling = SemanticNode.application(
            SemanticSymbols.arithmeticMultiply,
            .variable("a"),
            .variable("X")
        )
        XCTAssertEqual(
            try SemanticTypeChecker(environment: scaledEnvironment).type(of: scaling),
            .tangentVector(on: "M", dimension: dimension, at: "p")
        )

        let meaninglessVectorProduct = SemanticNode.application(
            SemanticSymbols.arithmeticMultiply,
            .variable("X"),
            .variable("X")
        )
        XCTAssertThrowsError(
            try checker.type(of: meaninglessVectorProduct)
        )
    }

    func testMetricFlatSharpDifferentialAndGradientHaveSpivakTypes() throws {
        let checker = SemanticTypeChecker(environment: environment())
        let flat = SemanticNode.application(
            SemanticSymbols.geometryFlat,
            .variable("g"),
            .variable("X")
        )
        XCTAssertEqual(
            try checker.type(of: flat),
            .cotangentVector(on: "M", dimension: dimension, at: "p")
        )

        let sharp = SemanticNode.application(
            SemanticSymbols.geometrySharp,
            .variable("g"),
            .variable("α")
        )
        XCTAssertEqual(
            try checker.type(of: sharp),
            .tangentVector(on: "M", dimension: dimension, at: "p")
        )

        let differential = SemanticNode.application(
            SemanticSymbols.geometryDifferential,
            .variable("f"),
            .variable("p")
        )
        XCTAssertEqual(
            try checker.type(of: differential),
            .cotangentVector(on: "M", dimension: dimension, at: "p")
        )

        let gradient = SemanticNode.application(
            SemanticSymbols.geometryGradient,
            .variable("g"),
            .variable("f"),
            .variable("p")
        )
        XCTAssertEqual(
            try checker.type(of: gradient),
            .tangentVector(on: "M", dimension: dimension, at: "p")
        )
    }

    func testVectorsInDifferentFibersCannotBePaired() throws {
        let checker = SemanticTypeChecker(environment: environment())
        let invalid = SemanticNode.application(
            SemanticSymbols.geometryPairing,
            .variable("α"),
            .variable("Y")
        )

        XCTAssertThrowsError(try checker.type(of: invalid)) { error in
            guard case .incompatibleGeometricContexts = error as? SemanticTypeError else {
                return XCTFail("Expected an incompatible-fiber diagnostic, got \(error)")
            }
        }
    }

    func testEinsteinIndicesAreScopedBindersWithVariance() throws {
        let endomorphism = GeometricTensorType(
            manifold: "M",
            dimension: dimension,
            location: .atPoint("p"),
            variance: [.contravariant, .covariant]
        )
        let vector = GeometricTensorType(
            manifold: "M",
            dimension: dimension,
            location: .atPoint("p"),
            variance: [.contravariant]
        )
        let result = try EinsteinIndexValidator().resultType(
            of: [
                IndexedTensorTerm(
                    symbol: "T",
                    type: endomorphism,
                    indices: [
                        TensorIndex(symbol: "i", variance: .contravariant, space: "M"),
                        TensorIndex(symbol: "j", variance: .covariant, space: "M")
                    ]
                ),
                IndexedTensorTerm(
                    symbol: "X",
                    type: vector,
                    indices: [
                        TensorIndex(symbol: "j", variance: .contravariant, space: "M")
                    ]
                )
            ]
        )

        XCTAssertEqual(result?.variance, [.contravariant])

        let separatelyScoped = try EinsteinIndexValidator().resultType(
            of: [
                IndexedTensorTerm(
                    symbol: "T",
                    type: endomorphism,
                    indices: [
                        TensorIndex(symbol: "i", variance: .contravariant, scope: "lhs"),
                        TensorIndex(symbol: "j", variance: .covariant, scope: "lhs")
                    ]
                ),
                IndexedTensorTerm(
                    symbol: "X",
                    type: vector,
                    indices: [
                        TensorIndex(symbol: "j", variance: .contravariant, scope: "rhs")
                    ]
                )
            ]
        )
        XCTAssertEqual(
            separatelyScoped?.variance,
            [.contravariant, .covariant, .contravariant]
        )

        XCTAssertThrowsError(
            try EinsteinIndexValidator().resultType(
                of: [
                    IndexedTensorTerm(
                        symbol: "T",
                        type: endomorphism,
                        indices: [
                            TensorIndex(symbol: "i", variance: .contravariant),
                            TensorIndex(symbol: "j", variance: .covariant)
                        ]
                    ),
                    IndexedTensorTerm(
                        symbol: "α",
                        type: geometricTensor([.covariant], at: "p"),
                        indices: [
                            TensorIndex(symbol: "j", variance: .covariant)
                        ]
                    )
                ]
            )
        ) { error in
            XCTAssertEqual(
                error as? EinsteinIndexError,
                .cannotContractSameVariance(index: "j", variance: .covariant)
            )
        }
    }

    func testGeometricTypesRoundTripThroughJSON() throws {
        let original = SemanticType.metricField(on: "M", dimension: dimension)
        let encoded = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(SemanticType.self, from: encoded)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(
            original.description,
            "Tensor(0,2) field on M [metric]"
        )
    }

    func testGeometricSourceDialectBuildsTypedUnicodeDocument() throws {
        let source = """
        manifold M dimension n
        point p ∈ M
        metric g on M
        vector X at p
        covector α at p
        tensor T type (1,1) at p
        scalar field f on M

        let X♭ = ♭(g, X)
        let α♯ = ♯(g, α)
        let df = d(f, p)
        let gradf = ∇(g, f, p)
        :type α ⊗ X
        """

        let document = try GeometricDialectParser().parse(
            source,
            sourceName: "SpivakGeometry.dlgeo"
        )

        XCTAssertEqual(document.sourceName, "SpivakGeometry.dlgeo")
        XCTAssertEqual(
            document.environment["X♭"],
            .cotangentVector(on: "M", dimension: dimension, at: "p")
        )
        XCTAssertEqual(
            document.environment["α♯"],
            .tangentVector(on: "M", dimension: dimension, at: "p")
        )
        XCTAssertEqual(
            document.environment["df"],
            .cotangentVector(on: "M", dimension: dimension, at: "p")
        )
        XCTAssertEqual(
            document.environment["gradf"],
            .tangentVector(on: "M", dimension: dimension, at: "p")
        )
        XCTAssertEqual(document.expressions.count, 5)
    }

    func testGeometricDialectRejectsMatrixWithoutMeaning() {
        let source = """
        manifold M dimension 2
        point p on M
        matrix A at p
        """

        XCTAssertThrowsError(try GeometricDialectParser().parse(source)) { error in
            XCTAssertTrue(error.localizedDescription.contains("coordinate representation"))
        }
    }

    func testAtomicSessionRejectsStaleComputationPublication() async throws {
        let original = program(printing: "old")
        let session = DiffLangAtomicSession(program: original)
        let snapshot = await session.snapshot()
        let computation = await DiffLangSnapshotExecutor().run(snapshot)

        let replacement = try await session.replaceProgram(
            program(printing: "new"),
            ifRevision: snapshot.revision
        )
        XCTAssertEqual(replacement.revision, 1)
        let published = await session.publish(
            computation.result,
            basedOn: computation.sourceRevision
        )
        XCTAssertFalse(published)

        let current = await session.snapshot()
        XCTAssertNil(current.lastResult)
        XCTAssertEqual(current.program, program(printing: "new"))
    }

    func testAtomicBindingTransactionFeedsSnapshotComputation() async throws {
        let program = DiffLangProgramIR(
            modules: [
                DiffLangModuleIR(
                    kind: .program,
                    name: "main",
                    body: [
                        .output(values: [.variable("x")], source: .unknown)
                    ]
                )
            ]
        )
        let session = DiffLangAtomicSession(
            program: program,
            bindings: ["x": .real(1)]
        )
        let initial = await session.snapshot()
        let updated = try await session.transactBindings(
            ifRevision: initial.revision
        ) { bindings in
            bindings["x"] = .real(42)
        }
        XCTAssertEqual(updated.revision, 1)

        let computation = await DiffLangSnapshotExecutor().run(updated)
        XCTAssertEqual(computation.result.transcript, "42\n")
        let published = await session.publish(
            computation.result,
            basedOn: computation.sourceRevision
        )
        XCTAssertTrue(published)
    }

    private func environment() -> SemanticTypeEnvironment {
        SemanticTypeEnvironment(
            variables: [
                "M": .manifold(ManifoldType(name: "M", dimension: dimension)),
                "p": .point(manifold: "M"),
                "q": .point(manifold: "M"),
                "g": .metricField(on: "M", dimension: dimension),
                "X": .tangentVector(on: "M", dimension: dimension, at: "p"),
                "Y": .tangentVector(on: "M", dimension: dimension, at: "q"),
                "α": .cotangentVector(on: "M", dimension: dimension, at: "p"),
                "f": .function(
                    parameters: [.point(manifold: "M")],
                    result: .float64
                )
            ]
        )
    }

    private func geometricType(
        _ variance: [Variance],
        at point: String
    ) -> SemanticType {
        .geometricTensor(geometricTensor(variance, at: point))
    }

    private func geometricTensor(
        _ variance: [Variance],
        at point: String
    ) -> GeometricTensorType {
        GeometricTensorType(
            manifold: "M",
            dimension: dimension,
            location: .atPoint(point),
            variance: variance
        )
    }

    private func program(printing text: String) -> DiffLangProgramIR {
        DiffLangProgramIR(
            modules: [
                DiffLangModuleIR(
                    kind: .program,
                    name: "main",
                    body: [
                        .output(values: [.string(text)], source: .unknown)
                    ]
                )
            ]
        )
    }
}
