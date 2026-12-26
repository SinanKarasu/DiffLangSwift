# Executable DiffLang IR

## Decision

DiffLang has one mathematical expression graph and a separate, versioned
program envelope:

```text
DiffLang source
      |
      v
provisional parser AST
      |
      v
DiffLangProgramIR v2
  - modules and parameters
  - statements and control flow
  - source positions
  - SemanticNode expressions
      |
      +---------------------------+
      |                           |
      v                           v
Swift reference interpreter    Julia lowerer
macOS / iOS / visionOS         macOS
```

The parser AST is replaceable. `DiffLangProgramIR` is the executable contract.
`SemanticNode` remains the representation of mathematical intent inside that
contract, rather than acquiring a second runtime-only expression tree.

## Why two structural levels exist

An expression graph is well suited to mathematical operations, bindings,
types, differentiation, and independent passes. A program also needs ordered
statements, module entry points, return flow, assignment, branches, loops, and
source mapping. Encoding all of those as positional operator applications made
the former `semanticProgram` difficult to validate and execute.

`DiffLangProgramIR` therefore provides the control-flow envelope while reusing
semantic expressions. It is `Codable`, `Hashable`, and `Sendable`; a serialized
program can be inspected, cached, tested, or passed to another runtime without
SwiftUI, WebKit, Julia, or LanguageWorkbench.

## Reference semantics

`DiffLangReferenceInterpreter` is a pure-Swift implementation in
`DiffLangSwiftCore`. It currently supports:

- scalar arithmetic, comparisons, Boolean operations, and common builtins;
- lexical call scopes, functions, subroutines, programs, and return values;
- immutable `let` bindings, mutable `var` bindings, checked assignment, output,
  conditional flow, bounded numeric loops, and cooperative task cancellation;
- dense real tensor values and pointwise arithmetic;
- dense coordinate identity tensors through `identity(n)`;
- vector dot products, matrix-vector multiplication, and matrix multiplication;
- mean reduction;
- centered finite-difference gradients for real scalars and dense real tensors;
- structured diagnostics, source positions, runtime events, and final program
  variables.

The interpreter is intentionally a reference implementation, not an optimizer.
Its value is a small, deterministic definition of observable DiffLang behavior
that can run under visionOS without LLVM or dynamic compilation.

## Julia on macOS

`JuliaProgramLowerer` lives in the optional `DiffLangJuliaAdapter` target. It
currently lowers the scalar/function/control-flow subset of the same serialized
IR and executes it through `JuliaCore`. It validates `let`/`var` rules before
emitting Julia and lowers `identity(n)` through Julia's `LinearAlgebra` standard
library. Julia-specific source, launch policy, and output normalization remain
below the IR boundary.

A conformance fixture serializes one program IR, decodes it, executes it with
both the Swift interpreter and Julia, and requires identical transcript output.
The first such test exposed a real formatting difference (`144` versus
`144.0`); canonical DiffLang formatting is now supplied by the Julia adapter.

Julia lowering does not yet claim tensor or differentiation capabilities. In
particular, the IR preserves a gradient request while the adapter reports that
no Julia differentiation package has been selected. This is preferable to
silently choosing an ecosystem dependency as language semantics.

## Runtime capabilities

Capabilities are advertised as data:

```text
scalarArithmetic
functions
controlFlow
tensorValues
tensorContraction
numericalDifferentiation
cooperativeCancellation
```

The Swift reference interpreter currently advertises all of these. The Julia
lowerer advertises the scalar, function, and control-flow subset. Future Metal,
symbolic, embedded Julia, or remote backends should declare what they can
actually execute and reject unsupported nodes before launching work.

## Current limitations

- The source parser is still provisional and only supports a compact language
  slice. Multiline branches and loop bodies need a real block parser.
- Dense tensor values have an IR constructor but no settled surface syntax.
- Numerical gradients establish semantics but are not intended as a
  high-performance differentiation engine.
- Runtime values are dynamically checked. Static checking of whole executable
  programs is a subsequent pass over `DiffLangProgramIR`.
- The Swift interpreter is synchronous with cooperative cancellation checks;
  resumable sessions, stepping, and breakpoints remain runtime-protocol work.
- Julia runs in a fresh process and supports only the subset its lowerer
  advertises.

## Next steps

1. Add a whole-program verifier for module names, calls, arity, statement types,
   return types, and capability requirements.
2. Replace the provisional line parser with a parser that produces nested block
   structure and precise source ranges.
3. Define structured runtime sessions for pause, continue, step, cancellation,
   and variable observation.
4. Add tensor literal syntax without reducing tensors to nested generic lists.
5. Introduce a derivative whose value is a linear map; retain gradient as a
   Euclidean convenience.
6. Design Metal and Julia differentiation adapters against the same conformance
   fixtures rather than extending the IR with backend names.
