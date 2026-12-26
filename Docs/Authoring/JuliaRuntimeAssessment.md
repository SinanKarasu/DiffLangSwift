# Julia runtime assessment

## Working vertical slice - 2026-09-05

Julia execution is isolated in the sibling package
`JuliaCore`:

```text
Authoring Lab Run button
        -> CellEvaluator
        -> DiffLangJuliaAdapter
        -> JuliaCore
        -> JuliaProcessRuntime
        -> official Julia executable
        -> inline cell output
```

`JuliaCore` is the stable interface. It owns no UI, `Process`, C ABI, GPU, or
`libjulia` knowledge. `JuliaProcessRuntime` is the first concrete macOS adapter;
it executes source through standard input, captures output and diagnostics, and
does not open Terminal. The conformal-exponent example evaluates to `2.0` in the
package test suite.

The current process adapter starts a fresh Julia process for each cell. This is
a deliberate first implementation: a persistent document session,
cancellation, rich MIME values, and mapping Julia stack frames back to
manuscript source ranges can evolve without changing the authoring model.

## Boundary rule

The authoring system owns this language-neutral contract:

```swift
protocol CellEvaluator: Sendable {
    var language: String { get }
    func evaluate(_ request: CellEvaluationRequest) async throws
        -> CellEvaluationResult
}
```

`DiffLangJuliaAdapter` translates between that contract and `JuliaRuntime`.
Neither package imports the other's UI or semantic graph. A future persistent,
embedded, remote, or GPU-aware Julia implementation can replace the process
adapter without changing manuscript parsing and rendering.

Julia also receives executable `DiffLangProgramIR` through
`JuliaProgramLowerer`. This is a macOS optimization/ecosystem path. The same IR
is executed directly by `DiffLangReferenceInterpreter` on Apple platforms,
including visionOS, without making Julia or LLVM part of the portable runtime.

## Next milestones

1. Define a persistent, actor-isolated Julia session protocol.
2. Add cooperative cancellation and execution time limits.
3. Return structured MIME bundles in addition to plain text.
4. Map diagnostics to cell identifiers and source ranges.
5. Discover runtime capabilities, including optional GPU backends, rather than
   baking backend names into the document syntax.
6. Evaluate Julia-on-Metal independently before promising it as an available
   execution capability.
