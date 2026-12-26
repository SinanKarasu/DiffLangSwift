# DiffLang Language Reference

The canonical numerical geometry entry added on 2026-10-24 is documented in
[Canonical geometry](CanonicalGeometry.md). It supports `map`, chart functions,
explicit point/vector values, `let`/`var`, and reference numerical evaluation.
The two older slices described below remain available through their explicit
entry points; their syntax is not implicitly mixed into canonical programs.

## Status

This is the first language reference for the experimental DiffLang source
surface as of 2026-09-08. It records what exists now, distinguishes that from
the intended language, and deliberately refuses to turn accidental parser
behavior into a promise.

DiffLang currently has two source slices:

- the **geometric dialect**, a typed, coordinate-free declaration and
  expression language; and
- the **executable dialect**, a small imperative language inherited from the
  Basic Interpreter and lowered into the versioned `DiffLangProgramIR`.

They now share an ANTLR lexer, expression grammar, and editor-facing syntax
service, while retaining separate semantic entry rules and lowering paths. The
geometric dialect is the direction of the language. The executable dialect is
a working control-flow scaffold and reference-runtime fixture. It may be
replaced without nostalgia when a better source model is ready.

## Language principles

### Geometry precedes coordinates

A tensor is a geometric object. A matrix or multidimensional array is one
possible coordinate representation. DiffLang therefore keeps manifold,
fiber, variance, tensor product, contraction, differential, and metric
operations in semantic IR. Loops, storage, SIMD, Metal, and Julia arrays appear
only during lowering.

### Meaning precedes spelling

Unicode, ASCII, and LaTeX are not separate operations. They are accepted or
rendered notations for one stable semantic symbol. For example, `⊗`,
`tensorProduct`, `otimes`, and `\\otimes` should all denote tensor product at
the appropriate source or rendering boundary. The current source parser
accepts the first two and the `otimes` call alias.

### Incomplete source is not invalid mathematics

An editor will eventually represent holes, selections, and partially written
expressions in an edit tree. Only completed regions lower into typed semantic
IR. This keeps cursor mechanics out of the mathematical ontology.

### Execution is a capability

The semantic graph does not name Swift, Julia, Metal, or any other backend.
A runtime advertises capabilities and either evaluates a supported operation
or reports that it cannot. The pure-Swift reference interpreter defines the
portable baseline for macOS, iOS, and visionOS.

## Lexical conventions

Source files are UTF-8. In the ANTLR front end, identifiers may begin with a
Unicode identifier-start character or `_` and may continue with Unicode
identifier-continue characters, `_`, `♭`, or `♯`. A terminal `$` retains the
executable dialect's string-variable convention. The dedicated characters
`∇`, `♭`, and `♯` are also accepted as operator names. The older runtime
lowering paths still contain ASCII-oriented parsing code; replacing those with
generated visitors is implementation work, not a language restriction.

Examples of current identifiers include:

```text
M
p
X
α
X♭
gradf
```

In the geometric dialect, `//` begins a line comment. Blank lines are ignored.
Declarations are order-dependent: a manifold must be declared before a point
on it, and a point before tensors in its fiber.

## Geometric declarations

### Manifold

```text
manifold M dimension n
manifold S dimension 2
```

The dimension is either a nonnegative integer or a symbolic identifier. `M`
has type `Manifold(n)`.

### Point

Unicode and ASCII membership spellings are equivalent:

```text
point p ∈ M
point q on M
```

The declared manifold must already exist.

### Metric

```text
metric g on M
```

A metric is retained as a symmetric, nondegenerate `Tensor(0,2)` field over
`M`, rather than lowered to a matrix.

### Vector and covector

```text
vector X at p
covector α at p
```

These are refinements of geometric tensor type:

```text
Vector at p    = Tensor(1,0) at p = T_p M
Covector at p  = Tensor(0,1) at p = T*_p M
```

The point must already be declared.

### Tensor

```text
tensor T type (1,1) at p
tensor R type (1,3) at p
```

DiffLang follows the convention `Tensor(r,s)`, with `r` contravariant upper
slots and `s` covariant lower slots. Both ranks must be nonnegative. Slot order
is retained internally; `(r,s)` is only a compact count.

### Scalar field

```text
scalar field f on M
```

In the current type system this is a real-valued function from points of `M`.

### Matrix is intentionally not a geometric declaration

```text
matrix A at p   // error
```

The word `matrix` does not specify a transformation law. Declare a tensor,
metric, linear map, or—once coordinate syntax exists—an explicitly dense
coordinate value.

## Expressions and inferred bindings

A `let` line parses an expression, type-checks it against all preceding
bindings, and adds the inferred binding to the environment:

```text
let X♭ = ♭(g, X)
let α♯ = ♯(g, α)
```

A `:type` command type-checks and reports an expression without binding it:

```text
:type α ⊗ X
```

Bare expression statements are not currently accepted in geometric documents.

## Geometric operators

| Meaning | Preferred Unicode | Current ASCII form | Result |
| --- | --- | --- | --- |
| Tensor product | `α ⊗ X` | `tensorProduct(α, X)` | concatenated tensor slots |
| Musical lowering | `♭(g, X)` | `flat(g, X)` | covector in the same fiber |
| Musical raising | `♯(g, α)` | `sharp(g, α)` | vector in the same fiber |
| Differential | `d(f, p)` | `differential(f, p)` | covector at `p` |
| Metric gradient | `∇(g, f, p)` | `geometricGradient(g, f, p)` or `grad(g, f, p)` | vector at `p` |
| Pairing | — | `pair(α, X)` | scalar tensor in the same fiber |
| Explicit contraction | — | `contract(T, i, j)` | tensor with slots `i` and `j` removed |

The current parser uses zero-based integer slot positions for explicit
`contract`. This is a temporary callable surface, not the proposed indexed
notation.

### Tensor product

`⊗` is associative but not commutative. Both operands must have the same scalar
domain, dimension, manifold, and location. Their variance slots are preserved
in order.

```text
:type α ⊗ X
// Tensor(1,1) at p, with slots ordered covariant then contravariant internally
```

The displayed `(1,1)` count alone does not expose that order; the semantic type
does.

### Pairing and contraction

`pair(α, X)` contracts a covector with a vector in the same fiber. An explicit
contraction requires two distinct slots of opposite variance. Pairing objects
at different points is rejected even if their dimensions happen to agree.

### Flat and sharp

Given a metric `g`, flat lowers a vector and sharp raises a covector:

```text
let X♭ = flat(g, X)
let α♯ = sharp(g, α)
```

The metric and operand must live over the same manifold and compatible fiber.

### Differential and gradient

The differential exists without a metric:

```text
let df = d(f, p)       // df ∈ T*_p M
```

The metric gradient depends on `g`:

```text
let gradf = ∇(g, f, p) // gradf ∈ T_p M
```

Conceptually, `gradf` is `sharp(g, df)`. Keeping `d` primary avoids treating a
Euclidean coordinate gradient as the definition of differentiation.

## Scalar expression syntax

The shared small expression parser currently recognizes:

- integer, floating-point, string, and Boolean literals;
- variables and function-style operator calls;
- parentheses and commas;
- unary `+`, `-`, and `!`;
- exponentiation `^`, right-associative;
- `*`, `/`, and `%`;
- `+` and `-`;
- `<`, `<=`, `>`, and `>=`;
- `==` and `!=`; and
- `&&` and `||`.

This precedence list runs from tightest to loosest after primary expressions.
Tensor product `⊗` currently shares multiplicative precedence.

## Indexed tensors

The semantic core already represents a tensor index as a scoped symbolic
binder with a variance and optional space. It validates products of indexed
tensor terms:

- a term must have exactly one index for every tensor slot;
- each index variance must match its slot;
- an index may occur at most twice in one scope;
- two occurrences contract only when one is upper and one is lower;
- tensors and matching indices must belong to compatible spaces and fibers; and
- unrepeated indices survive as free result slots.

Surface notation such as the following is a design target, not accepted source
yet:

```text
T^i_j X^j
```

It will lower to explicit tensor product, permutation if necessary, and
contraction nodes. An index is never lowered directly to an integer loop
variable at the semantic level.

## Executable dialect

The executable dialect remains useful for defining program structure and a
portable runtime. It currently supports:

- `function`, `sub`, and `program` modules;
- parameters and lexical call scopes;
- immutable `let` and mutable `var` bindings, assignment, and `return`;
- `print`;
- compact conditional and bounded numeric-loop forms;
- scalar arithmetic, comparisons, Booleans, and common builtins;
- dense real tensor values in IR;
- pointwise tensor arithmetic, dot product, matrix-vector and matrix-matrix
  multiplication, and mean reduction; and
- centered finite-difference gradients.

Example:

```text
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
```

`let` is the normal mathematical binding. It gives a name to a value without
claiming that the mathematical object varies. A coordinate identity matrix is
therefore written as an immutable binding:

```text
let I = identity(3)
```

`var` is reserved for genuinely mutable execution state. Assignment does not
declare a name: `counter = counter + 1` is legal only after a declaration such
as `var counter = 0`. Reassigning a `let`, a function parameter, or a value
provided by the host runtime is an error. Variation over a manifold, along a
curve, or with respect to a parameter remains a mathematical operation rather
than storage mutation.

The `identity(n)` reference-runtime builtin currently produces an `n × n`
dense real coordinate tensor. A future geometric identity map will remain a
coordinate-free semantic object until backend lowering.

This syntax is provisional. The durable contract is the version-2,
`Codable`, `Hashable`, and `Sendable` `DiffLangProgramIR`, whose expressions
are shared `SemanticNode` values.

## Runtime and concurrency semantics

`DiffLangAtomicSession` serializes only coherent state transitions:

- snapshot the current program, bindings, result, and revision;
- replace a program;
- apply a binding transaction; and
- publish a result if its source revision remains current.

Parsing, checking, tensor operations, and execution happen outside the actor.
Compare-and-swap publication prevents an old computation from overwriting a
newer document. Atomicity belongs to document revisions and binding maps, not
to every numerical element.

## Diagnostics

Geometric errors carry a one-based source line. Current checks include duplicate
declarations, unknown manifolds or points, malformed ranks, incorrect operator
arity, unknown variables, incompatible manifolds or fibers, illegal
contractions, and misuse of metric operations.

The reference interpreter returns structured runtime diagnostics and a status
rather than requiring a process crash. Source ranges will become more precise
when the provisional line parser is replaced.

## File extensions and tools

The current examples use:

- `.dlgeo` for the temporary geometric source slice; and
- `.dl` for executable programs.

Commands:

```bash
swift run difflangswift --check-geometry Examples/SpivakGeometry.dlgeo
swift run difflangswift --check-geometry Examples/SpivakGeometryASCII.dlgeo
swift run difflangswift --emit-ir Examples/Functions.dl
swift run difflangswift --run Examples/Functions.dl
```

The extension split is descriptive, not a long-term language decision.

## Planned language work

The next semantic work should proceed from mathematical meaning rather than
from the Basic Interpreter grammar:

1. typed indexed surface syntax and explicit contraction lowering;
2. general derivatives whose values are linear maps;
3. smooth maps, tangent maps, pullbacks, and pushforwards;
4. charts, coordinate frames, and explicit coordinate lowering;
5. tensor fields as sections of bundles;
6. connections, covariant derivatives, differential forms, and curvature;
7. incomplete-source and structured-editing representations; and
8. a unified block parser for geometric declarations and executable program
   structure.

The Basic Interpreter has done its job if it lets these ideas run early enough
to expose design mistakes. It has no privileged claim on the eventual language.
