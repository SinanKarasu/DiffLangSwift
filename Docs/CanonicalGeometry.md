# Canonical geometry: decisions and first implementation

Decision record, 2026-10-24.

## Decisions accepted in discussion

- Use `map` for mathematical maps, with explicit parameter domains and codomain.
- Preserve points, tangent vectors, coordinate arrays, charts, and manifolds as
  distinct values. This follows the point/vector distinction recalled
  from Foley and van Dam, extended to manifold and tangent-space identities.
- Keep `let` immutable and `var` reassignable. Fields and maps vary over their
  domains without mutable bindings. Map closures capture existing values by
  snapshot; reassignment does not create reactive subscriptions.
- Prefer Unicode source and retain dependable ASCII alternatives. `→` and `->`
  have the same syntax role. `γ` and `gamma` remain different identifiers.
- Build an explicit ANTLR grammar, generated lowering, and portable reference
  semantics. The inherited BASIC grammar is a historical starting point;
  compatibility entry rules do not define the new source language.
- Keep Markdown/LaTeX manuscript parsing outside the code grammar. A document
  host dispatches fenced cells to an explicitly selected evaluator. No fallback
  parser tries to rescue malformed canonical code as a different language.
- Later classical notation/preparser adapters must translate into this canonical
  source or IR with source mapping. They do not secretly alter core precedence.
- CAS and accelerated backends consume typed operations/IR. Sage on the Mac,
  KelvinCore, and Dr.Jit do not contribute required source-language keywords.

The accompanying math keyboard should insert these same declarations and calls,
with editable placeholders; Unicode symbols alone are insufficient. Manifold,
chart, metric, connection, and Christoffel construction templates should explain
their required context. Only the first two are implemented as declarations in
this slice. Levi-Civita is metric-derived; Christoffel symbols require a chosen
chart/frame and do not transform as a tensor.

## Run the first programs

Workbench loading, added 2026-10-25:

- Choose **Geometry Workbench** in the sidebar, then **Open .dlgeo…**. This loads
  plain canonical source into the program editor. Use its Analyze/Run controls
  and variable inspector. Open protects edits with Save/Cancel/Discard; Save
  writes plain `.dlgeo` text. Analyze checks syntax; Run checks runtime domains.
- In **Authoring Lab**, the existing Open dialog now also accepts `.dlgeo`.
  This imports the source into a fenced `difflang` cell in a new, unsaved `.dlmd`
  manuscript. It does not associate the manuscript with the original program's
  URL. Run the imported cell explicitly and save the manuscript separately.
- `.dlmd` continues to open directly as a manuscript. The older `.dlgeo`
  SpivakGeometry examples use the earlier declaration dialect: place those in a
  `geometry` cell for its type checker. The file extension alone does not select
  that dialect, and the canonical loader does not guess/fall back.

Plot samples remain textual results here; this change does not add a plot view.

From the DiffLangSwift repository:

```bash
swift run difflangswift --run-geometry Examples/NotebookChartFunction.dlgeo
swift run difflangswift --run-geometry Examples/EuclideanMaps.dlgeo
```

`--run-geometry` explicitly selects the canonical entry and prints JSON for
evaluated bindings and displayed results. `--run` retains the older executable
entry. `--check-charts` retains the earlier declaration-only checker.

Swift callers use:

```swift
let program = try GeometryProgramParser().parse(source)
let result = try GeometryReferenceRuntime().run(program)
print(result.textualOutput)
```

`GeometryProgram` is versioned, Codable, Hashable, and Sendable. It contains
explicit declaration/map/binding nodes. Since format version 2 (2026-12-23) its
expressions are ordinary `SemanticNode` trees, the same type used by the rest of
DiffLang, and each statement carries a `SemanticSourceMap` for them. The earlier
separate expression type is gone. In that tree:

- built-in calls use the function's own symbol (`sin` is `elementary.sine`);
  other calls are `geometry.apply(callee, arguments...)`;
- `label = value` arguments are attributes on the call;
- integers keep their digits, and a real literal keeps its spelling as an
  attribute when binary64 cannot hold it. The reference evaluator uses binary64;
  an exact backend can read the digits.

Evaluation validates argument/result domains, coordinate ranges, and fibers.
This is not yet a complete static type checker or proof of smoothness.

## Source supported now

```text
manifold M dimension 3
chart std on M coordinates (x, y, z in (0, ∞))
map f on std = x + y^2 + z^3
let p = coordinates(std, [1, 2, 3])
let answer = f(p)
```

The last result is 32. A chart function has its own coordinate scope. It accepts
a point represented in that chart or one real argument per coordinate. Its
codomain is Real unless an arrow names another, as in
`map F on uv → E3 = coordinates(space, [u, v, u*v])`. Coordinate names are not global
variables. Different charts may use the same names. Ranges are open intervals;
finite numeric bounds and signed `∞`/`infinity` are supported.

```text
let E2 = Euclidean(2)
let c = cartesian(E2)
map γ(t: Real) → E2 = coordinates(c, [t, t^2])
let p = γ(1)
let v = tangentVector(c, p, [1, 2])
let q = p + v
```

`Euclidean(n)` establishes a Euclidean manifold identity when bound with `let`.
An alias retains that identity. `manifold M dimension n` alone supplies no
Euclidean metric. The implemented reference slice requires positive concrete
dimensions. Map parameters can be `Real`, `Bool`, or an existing manifold name;
the last means a point on that manifold. For example:

```text
map identity(p: E2) -> E2 = p
```

`coordinates(chart, array)` explicitly constructs a point and checks its range.
`components(chart, pointOrVector)` explicitly extracts an ordinary array.
`tangentVector(chart, point, array)` constructs a vector in that point's tangent
space, expressed in the chart's coordinate basis. The array alone is neither
a point nor a tangent vector.

For canonical Euclidean coordinates, `p + v` translates p by a vector based at
p; `q - p` produces a displacement vector based at p. `p + q` and scalar-times-
point are rejected. Vectors in the same represented fiber support addition,
subtraction, and scalar multiplication. Different base points require explicit
transport/identification, not silent component addition. Other charts require
explicit transitions; those are not implemented yet.

Ordinary functions include sin, cos, tan, sqrt, exp, log, abs, and atan2.
`pi` and `π` denote the same constant. Domain failures and nonfinite arithmetic
produce diagnostics rather than NaN-filled geometry. Map names and parameters
are case-sensitive; keywords remain case-insensitive. Builtin operation names
currently use the documented spelling and cannot be shadowed globally.

## Expression and editing rules

- Power is right-associative: `2^3^2` is 512.
- Power binds before unary minus: `-2^2` is −4; `2^-3` is 0.125.
- Arrays use brackets and zero-based indexing. Function application/indexing
  use postfix syntax and may be chained. Empty calls and arrays are syntactic
  values; their validity depends on the called operation.
- `=` binds or assigns. Comparisons use `==`, `!=`/`≠`, `<`, `<=`/`≤`, `>`,
  `>=`/`≥`. Boolean operations use `&&`, `||`, and `!`.
- Named arguments use `label = value`; the current builtins using them are plot
  and numerical derivative requests. User maps take positional arguments.
- Statements end at newline or semicolon. Colon is reserved for parameter
  annotations in this entry; BASIC colon-separated statements are excluded.
- Continue after a binary operator or after `=` in a map definition. Lists and
  parenthesized expressions can span lines. Newlines before a trailing closing
  delimiter are accepted. A newline before an operator is not an implicit join.
- Comments remain hidden-channel tokens; incomplete code stays an editor state.
  The `geometryProgram` mode uses the existing assessment/completion service.
- There is no implicit multiplication, raw LaTeX command parsing, tensor-index
  shorthand, GOTO, or prose interpretation in the canonical entry.

## Numerical reference operations

For a one-real-parameter map:

```text
let Dγ = differential(γ, 1)
let Jγ = jacobian(γ, 1)
let v = velocity(γ, 1)
let s = speed(γ, 1)
let κ = curvature(γ, 1)
plot(γ, window = [-2, 2], samples = 17)
```

`differential` returns a numerical differential record containing its target
point (for a point-valued map), n×1 matrix, parameter, step, and method. `jacobian`
returns the matrix as arrays; scalar output has a 1×1 derivative. `velocity`
returns a tangent vector. `speed` and `curvature` require canonical Euclidean
coordinates and the Euclidean metric. Plane curvature is signed using standard
orientation; space-curve curvature is unsigned. General-chart Christoffel or
connection corrections are not approximated by these operations.

The method is binary64 central differences. The optional `step=h` must be
positive and resolve distinct finite sample parameters. Curvature checks a
second step size to reject unresolved near-zero speeds. It is an error heuristic,
not a proof of regularity or a certified error bound. Difficult scales, small
features, and cancellation require method/step review. The Jacobian and scalar
speed/curvature outputs are approximate even though they print as ordinary reals.

`plot` returns a typed sample payload, not a native window or a rendered tube.
Its bounded sample count and backend identity are recorded. A MorphoVu renderer
can consume the samples while preserving point/manifold identity. No rendering
radius changes the curve's mathematical curvature.

## Symbolic derivatives and the scalar kernel

Added 2026-12-23 for MorphoVu's formula-to-solid path:

- `SymEngineDifferentiator` (product `DiffLangSymEngineAdapter`) returns the exact
  partial derivative of a scalar `SemanticNode` as another `SemanticNode`.
- `ScalarKernel` compiles scalar expressions to a flat instruction list evaluated
  in plain Swift. Equal subexpressions are computed once. It agrees with the
  reference evaluator, including on where an expression is undefined.
- `ParametricSurface` reads a surface formula and builds one kernel for the
  position and both partial derivatives. It also reads a map declared on the chart of
  a surface with values in Euclidean 3-space.

The `differential`, `jacobian`, `velocity`, `speed`, and `curvature` builtins
above still use central differences.

## Open subsets, transitions and exact curves

Added 2026-12-25; see [ManifoldFramework.md](ManifoldFramework.md). It replaces
these statements above: general transitions, symbolic coordinate bounds and
interval parameter domains now exist, and with a symbolic engine the curve
operations are exact. `cartesian(E)` now names its coordinates x, y, z up to
dimension 3, where it used x0, x1, x2.

## Host and plugin boundaries

`GeometryProgramCellEvaluator` implements the existing `CellEvaluator` protocol
for `difflang` cells and returns readable values. The Workbench now registers
this evaluator for `difflang` and explicitly registers the older interpreter for
`difflang-legacy`. Existing BASIC-style cells can select that fence tag; malformed
canonical cells never silently fall back to the older parser. The legacy runtime
workbench tab also remains available. The starter document and insertion snippet
use the canonical syntax. Other hosts must choose their registrations explicitly.

`GeometryNativeOperation` provides a small synchronous, pure local-operation
extension point. Registration rejects duplicate/builtin collisions. It is not
a dynamic binary plugin loader. A future asynchronous Sage/DeviceHub backend
should consume the IR through its own execution adapter with cancellation,
revision gating, assumptions, and provenance; network calls do not belong in
ANTLR visitors or the parser lock.

## Remaining deliberate work

Static checking of all map bodies, symbolic bounds, intervals as parameter
domains, general charts/transitions, subsets, and inverse branch obligations
come next. Metrics, connections, tensors, and geometric AD require their own
typed operation implementations. Existing Spivak tensor declarations remain
available through the earlier geometric-dialect entry until they migrate.

The graphics-book question remains a separate reading choice: coordinate-free
maps, affine point/vector distinctions, and differential geometry should guide
that selection. No book recommendation or dependency is assumed by this change.

## Verification recorded for this slice

`swift test -Xswiftc -warnings-as-errors` passes, including canonical/legacy cell
adapters and both executable cells in `FirstGeometryProgram.dlmd`. Coverage
includes lexical capture, point-domain checking, fiber mismatches, chart ranges,
Unicode completion/source spans, IR round trips, an injected native operation,
map aliases, operator precedence, and numerical curve checks.

The two command-line examples were also executed. The notebook function returns
32 by both point and coordinate arguments. The parabola at t=1 returns a
Jacobian approximately [[1],[2]] and curvature 0.17888543819998315. Parabola,
circle, and helix each produce a 17-point plot payload. No Sage session or native
plot-window verification was performed in this task.
