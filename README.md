# DiffLangSwift

DiffLangSwift is the canonical, importable home for the DiffLang mathematical
intermediate representation, its literate authoring model, and experimental
SwiftUI workbenches.

The project is deliberately layered. Applications can import the semantic or
document libraries without acquiring WebKit views, a Lisp runtime, an automatic
differentiation implementation, or a particular tensor package.

## Package products

| Product | Purpose | UI dependency |
| --- | --- | --- |
| `DiffLangSwiftCore` | ANTLR syntax services, typed semantic graph, operator registries, tensor-gradient intent, render/type passes | None |
| `DiffLangAuthoringCore` | Source-ranged Markdown/LaTeX document model, rendering pipeline, cell-evaluator boundary | None |
| `DiffLangAuthoringViews` | SwiftUI editor, persistent WebKit preview, locally bundled KaTeX | SwiftUI + WebKit |
| `DiffLangExperimentalViews` | Navigation catalog, typed-gradient demonstration, scratch pad, runtime adapter surface | SwiftUI |
| `DiffLangWorkbenchPlugin` | Executable DiffLang adapter for the neutral LanguageWorkbench package | None |
| `DiffLangReferenceAdapter` | Executes `difflang` cells and type-checks coordinate-free `geometry` cells | None |
| `DiffLangSymEngineAdapter` | Symbolic partial derivatives of `SemanticNode` expressions through the local `CPPSymEngine` package | None |
| `DiffLangJuliaAdapter` | Optional bridge from authoring cells to the runtime-neutral `JuliaCore` package | None |
| `difflangswift` | Command-line parser/semantic diagnostic tool | None |
| `DiffLangWorkbench` | Thin macOS host for the experimental-view catalog | SwiftUI |

An importing Swift package can depend on the repository and select only the
product it needs:

```swift
.package(url: "https://github.com/SinanKarasu/DiffLangSwift.git", branch: "main")

// In the importing target:
.product(name: "DiffLangSwiftCore", package: "DiffLangSwift")
```

DiffLangSwift is under the MIT license, see [LICENSE](LICENSE). Third-party parts keep
their own: the bundled KaTeX files are under the MIT license, and so is the ANTLR Python
grammar that the lexer started from (see `LICENSES`).

## Getting the sources

`Package.swift` looks for four packages in `../../Packages`, so clone them into this
layout:

```bash
mkdir -p DiffLang/Packages DiffLang/Projects
cd DiffLang/Packages
git clone https://github.com/SinanKarasu/CPPSymEngine.git
git clone https://github.com/SinanKarasu/ANTLRLanguageKit.git
git clone https://github.com/SinanKarasu/LanguageWorkbench.git
git clone https://github.com/SinanKarasu/JuliaCore.git
cd ../Projects
git clone https://github.com/SinanKarasu/DiffLangSwift.git
cd DiffLangSwift
```

| Package | Used for |
| --- | --- |
| CPPSymEngine | symbolic derivatives |
| ANTLRLanguageKit | editor services on top of ANTLR |
| LanguageWorkbench | language-neutral plugin contract and views |
| JuliaCore | running Julia cells on the Mac |

None of them depends on DiffLang. ANTLR and swift-markdown are fetched automatically.

## Build and test

The manifest uses Swift tools 6.4 and Swift 6 language mode.

```bash
swift build
swift test -Xswiftc -warnings-as-errors
```

The editor-facing ANTLR machinery is supplied by `ANTLRLanguageKit`. Regenerate the pinned ANTLR 4.13.2 Swift
front end after changing DiffLang's grammar:

```bash
./Scripts/generate-difflang-parser.sh
```

Inspect or execute the versioned IR without the app:

```bash
swift run difflangswift --emit-ir Examples/Functions.dl
swift run difflangswift --run Examples/Functions.dl
```

Type-check the first coordinate-free geometric dialect, including its Unicode
notation:

```bash
swift run difflangswift --check-geometry Examples/SpivakGeometry.dlgeo
swift run difflangswift --check-geometry Examples/SpivakGeometryASCII.dlgeo
```

Inspect the first source-mapped Math Sensibility diagnostics directly:

```bash
swift run difflangswift --analyze-expression 'sqrt(x ^ 2) == x'
```

Build a genuine ad-hoc-signed macOS application bundle:

```bash
./Scripts/build-workbench-app.sh debug
open .build/app/DiffLangWorkbench.app
```

Or build and open it in one step:

```bash
./Scripts/run-workbench-app.sh
```

The app bundle is generated output and is not committed.

## Documentation

- [`Docs/LanguageReference.md`](Docs/LanguageReference.md) is the evolving
  source-language reference. It labels current syntax, provisional syntax, and
  intended language work separately.
- [`Docs/Tutorial.md`](Docs/Tutorial.md) is a runnable first walk through the
  geometric and executable dialects.
- [`Docs/GeometricDialect.md`](Docs/GeometricDialect.md) records the first
  coordinate-free semantic vertical slice and its invariants.
- [`Docs/ExecutableIR.md`](Docs/ExecutableIR.md) defines the versioned program
  envelope and portable reference-runtime boundary.
- [`Docs/MathInputAssessment.md`](Docs/MathInputAssessment.md) evaluates the
  local keyboard experiments and proposes a semantic structured-input
  boundary.
- [`Docs/ANTLRFrontend.md`](Docs/ANTLRFrontend.md) documents the Unicode grammar,
  quiet editor assessment, and legal-follow-token completion API.
- [`Docs/MathSensibility.md`](Docs/MathSensibility.md) documents source-mapped
  ANTLR semantic lowering and the deterministic type, domain, assumption, and
  dimensional-analysis passes intended to support a smart mathematical editor.

The BASIC-derived parser is treated as executable scaffolding, not as the
design authority for the eventual language.

## Architectural direction

DiffLang is a typed interchange representation of mathematical intent, not a
source-language replacement and not a lowest-common-denominator syntax tree.

```text
Markdown / LaTeX / future language adapters
                    │
                    ▼
          DiffLang semantic graph
                    │
       ┌────────────┼─────────────┐
       ▼            ▼             ▼
  render/type   symbolic work   execution backends
       │                          │
       ▼                          ▼
 SwiftUI/KaTeX       tensor, AD, Scheme, Lisp, Julia…
```

The semantic core retains nodes such as a real tensor and a derivative request.
Backends answer “can I evaluate this node?” rather than forcing the document to
remember which implementation language should execute it.

Executable programs use a versioned `DiffLangProgramIR`. Module structure,
statements, source positions, and control flow are explicit; every expression
inside the program remains the same `SemanticNode` used by type checking and
rendering. The pure-Swift reference interpreter is the portable semantic
authority on macOS, iOS, and visionOS. Julia is an additional macOS lowering
target, not part of the IR definition. See
[`Docs/ExecutableIR.md`](Docs/ExecutableIR.md).

The geometric dialect keeps `Tensor(r,s)`, tangent and cotangent fibers,
metrics, tensor product, contraction, musical isomorphisms, differentials, and
metric gradients coordinate-free. Unicode and ASCII spellings resolve to the
same operator identities. Shared session access uses actor-isolated snapshots
and compare-and-swap result publication; expensive computation stays outside
that isolation boundary. See
[`Docs/GeometricDialect.md`](Docs/GeometricDialect.md).

The first integration-oriented path represents this objective:

```text
gradient(wrt: x) {
    mean(square(A * x - b))
}
```

Given types for `A`, `x`, and `b`, `SemanticTypeChecker` validates the
matrix/vector contraction and infers that the gradient has the same tensor shape
as `x`. The node remains a gradient request; the core does not prematurely lower
it to a particular automatic-differentiation API.

The next substantial semantic milestone is a general derivative whose value is
a linear map, followed by an adapter that lowers suitable nodes into
MultilinearMath and Swift Differentiation. Gradients should be a Euclidean
convenience derived from that more general model, not the foundation of it.

## Authoring model

The authoring library preserves the manuscript source as canonical input:

```text
Markdown/LaTeX source
        │
        ▼
MarkdownAuthoringParser
        │ source-ranged AuthoringBlock values
        ▼
AuthoringDocumentRenderer
        │ registered block renderers
        ▼
HTML fragments → persistent WKWebView + local KaTeX
```

Executable fenced cells use the small `CellEvaluator` boundary. Julia cells are
now connected through the optional `DiffLangJuliaAdapter`, which translates the
document request into `JuliaCore` and returns Julia's textual result inline in
the preview. DiffLang cells execute through `DiffLangReferenceAdapter` and the
portable Swift interpreter. Scheme, Lisp, tensor, and other future adapters can
implement the same protocol without becoming dependencies of the document
model.

## Experimental views

`DiffLangExperimentCatalogView` is public and can be embedded in another
SwiftUI application. It currently contains:

- an executable DiffLang workbench with an in-app editor, console, outline,
  runtime event log, diagnostics, and variable inspection;
- a typed tensor-gradient semantic demonstration;
- the consolidated Markdown/LaTeX authoring laboratory;
- a dependency-light scratch pad;
- a generic runtime console and adapter explanation.

See [`Docs/RuntimeAdapters.md`](Docs/RuntimeAdapters.md) and
[`Docs/LanguageWorkbench.md`](Docs/LanguageWorkbench.md).

## ANTLR syntax front end

The grammar under `Resources/Grammar` is connected to `DiffLangSwiftCore`
through generated Swift sources. `DiffLangSyntaxService` validates geometric,
executable, or expression source and can return ANTLR's legal next tokens at a
UTF-16 editor cursor. Existing semantic lowering remains in place while
generated visitors are compared against it; the branch does not silently swap
out working runtime behavior.

## Semantic extension sketch

The parser AST is lowered to `DiffLangRunResult.semanticProgram`. Mathematical
operations are stable symbols rather than an ever-growing set of tree cases:

```swift
let expression = SemanticNode.application(
    SemanticSymbols.gizmofy,
    .real(3)
)

var numeric = OperatorRegistry<Double>.numericDefaults {
    $0 * 10
}

let value = try SemanticTreeWalker(
    pass: NumericEvaluationPass(operators: numeric)
).walk(expression)
```

Extensions can provide concrete `SemanticOperator` definitions and independent
handlers for evaluation, LaTeX, simplification, differentiation, or future
execution-planning passes.

## Canonical geometry program

The new manifold/chart/map slice is available through an explicit ANTLR entry:

```bash
swift run difflangswift --run-geometry Examples/NotebookChartFunction.dlgeo
swift run difflangswift --run-geometry Examples/EuclideanMaps.dlgeo
```

[The manifold framework](Docs/ManifoldFramework.md) covers open subsets, changes
of chart and exact curve geometry, with the plan for what follows.
[Design decisions](Docs/DesignDecisions.md) records why the language is the way it is,
and is the place to start after time away.
See [Canonical geometry](Docs/CanonicalGeometry.md) for the decisions, current
syntax, point/vector semantics, numerical methods, and authoring-cell adapter.
