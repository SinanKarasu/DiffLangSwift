# The manifold framework

First slice, 2026-12-25, branch `manifold-framework`. DiffLang is a language for
manifolds. SageMath's manifold package set the pattern for its concepts. SageMath
is GPL: only its ideas are used here, everything is written from the mathematics,
and its source code was not consulted.

The rule that new operators are measured against:

> Each step leaves one value of a known kind, or says clearly why there isn't one.

[Design decisions](DesignDecisions.md) explains where it comes from, what it leads to,
and which parts are not built yet.

Run the examples:

```bash
swift run difflangswift --show-geometry Examples/NotebookPolarChart.dlgeo
```

```bash
swift run difflangswift --show-geometry Examples/GrayCurves.dlgeo
```

```bash
swift run difflangswift --show-geometry Examples/GrayPlaneCurves.dlgeo
```

## The notebook, in DiffLang

`DGTutorial1YT.ipynb` maps over like this:

| SageMath | DiffLang |
| --- | --- |
| `M = Manifold(3, 'M')` | `manifold M dimension 3` |
| `M.chart('x y z:(0,+oo)')` | `chart std on M coordinates (x, y, z in (0, ∞))` |
| `std.function(x+y^2+z^3)` | `map f on std = x + y^2 + z^3` |
| `M.diff_map(N, {(uv, xyz): [...]})` | `map F on uv → E3 = coordinates(space, [...])` |
| `M.open_subset('U', coord_def={std: (y!=0, x<0)})` | `open U on std where y ≠ 0 \|\| x < 0` |
| `U.chart('r:(0,+oo) phi:(0,2*pi) t')` | `chart polar on U coordinates (r in (0, ∞), φ in (0, 2*π), t)` |
| `transition_map(...)`, `set_inverse(...)` | `transition polar → std = [...] inverse [...]` |
| `std.restrict(U)` | not needed: `std` also describes the points of U |
| `polar.plot(std)` | not yet |

The notebook's inverse uses `atan2(y, x)`. Its values lie in (-π, π], but φ lies in
(0, 2π), so it is wrong for every point with y < 0. DiffLang rejects it and shows
such a point. `π - atan2(y, -x)` has the right branch.

## Rules

- **A point belongs to a manifold; a chart only describes it.** A function defined
  on one chart accepts a point given in another, once a transition connects them.
  `convert(chart, p)` and `components(chart, p)` follow declared transitions through
  any number of charts. Tangent vectors are carried by the Jacobian.
- **A chart covers its whole manifold.** Declare an open subset first when it does not.
- **An open subset is a manifold.** Its points are accepted wherever points of the
  larger manifold are. A point of the larger one is accepted if it meets the condition.
- **Transitions are checked, not proved.** At 64 fixed points of the source chart the
  result must lie in the target's range, and in the subset, and the inverse must
  return the starting point. Smoothness is not checked.
- **Only Euclidean spaces have a metric.** Other charts of them get theirs from the
  transition: `metricMatrix(polar, p)` is [[1, 0], [0, r²]].

`open`, `where`, `transition` and `inverse` are keywords only in these declarations.

## Curves

| Call | Meaning |
| --- | --- |
| `velocity(γ, t)`, `unitTangent(γ, t)`, `acceleration(γ, t)` | tangent vectors at γ(t) |
| `speed(γ, t)`, `curvature(γ, t)`, `torsion(γ, t)` | signed curvature in the plane, unsigned in space |
| `speed(γ)`, `curvature(γ)`, `torsion(γ)` | the same as functions of the parameter, with a formula |
| `arcLength(γ, a, b)` | adaptive Simpson integration of the exact speed |
| `dot(v, w)`, `norm(v)`, `complexStructure(v)` | metric operations, and Gray's J |
| `jacobian(F, [u, v])` | the matrix of a map of several real parameters |
| `let I = interval(a, b)`, `map γ(t: I) → E` | a curve on an open interval |

### Families

A map can have several parameter lists. Gray's `ellipse[a_, b_][t_] := ...` is

```text
map ellipse(a: Real, b: Real)(t: Real) → E2 = coordinates(plane, [a*cos(t), b*sin(t)])
let γ = ellipse(3, 2)
let κ = curvature(ellipse(3, 2), 0)
```

`ellipse(3, 2)` is an ordinary map, called `ellipse(3, 2)` in results. The parameters
can be points as well as numbers, and inside a map they can depend on its variable.
Operations on curves take a member, not the family. `GrayPlaneCurves.dlgeo` has eleven
curves of Chapters 1 and 2 with his parametrizations.

### How derivatives are found

A map is first rewritten as formulas in its own parameters, substituting the maps
and transitions it uses, and then differentiated by SymEngine. That is why a curve
given in polar coordinates has the same curvature as its Cartesian form. A map that
has no such formula, or a runtime without a symbolic engine, falls back to central
differences for the five original operations. The result of `differential` records
which method was used, and `step = h` asks for the estimate.

At zero speed, `curvature(γ, t)` reports that it is undefined. The function
`curvature(γ)` is the bare formula: exactly at a cusp it fails with a division by
zero, but where rounding leaves a tiny speed it can return a very large number.

## Boundaries of this slice

- The command line and the macOS Workbench use SymEngine. Its visionOS build is not
  thread safe, so other hosts pass an engine explicitly.
- Formulas are not simplified by identities such as sin² + cos² = 1. Values are
  right, but the printed curvature of a circle is long.
- The clothoids of Gray's Chapter 2 are missing: they are defined by an integral, and
  no map can be an integral yet. So are his curves defined through another curve's
  derivative, such as the circle involute: they evaluate, but have no formula.
- `asinh`, `acosh` and `atanh` are missing. The compiled form of `sinh` and `tanh`
  loses relative precision near zero, and `tanh` has no value above about 354.
- Charts have at most one declared transition per pair, and none is derived from
  others symbolically.

## Proposed order from here

| Step | Gray | Adds to the language | As in Sage |
| --- | --- | --- | --- |
| 1. Curve families (done, except clothoids) | 1–2 | hyperbolic and inverse functions, curves with parameters | curves |
| 2. New curves from old | 3–5 | evolutes, involutes, implicit curves, curve from curvature (an ODE solver) | maps |
| 3. Fields | 7–9 | vector fields and forms as values, brackets, `d` | vector fields, forms |
| 4. Surfaces | 10–13 | patches, `metric` declarations, pullback, first and second fundamental forms | submanifolds, metrics |
| 5. Intrinsic geometry | 17–18, 24–26 | connections, Christoffel symbols, geodesics, Riemann curvature | Levi-Civita connection |

Each step should end with one laboratory of the book running on it.

## Computational and exact numbers

Decided 2026-12-25: numbers stay computational (binary64) for now, with hooks for an
exact mode later. The hook is the protocol `GeometryArithmetic`, passed to
`GeometryReferenceRuntime(arithmetic:)`. It decides the value of a literal and of π,
every operation on numbers, and the formula a number becomes when a map that uses it
is differentiated. `Binary64Arithmetic` is the only implementation. Today
`let a = 1/3` enters a formula as a decimal, while `1/3` written inside a map is exact.

An exact mode still needs:

1. a case of `GeometryValue` for exact numbers, accepted by `GeometryEvaluator.scalar`
   and shown by the command line and the Workbench;
2. exact coordinates in points and vectors, which hold binary64 numbers;
3. a rule for comparisons that cannot be decided exactly;
4. the choice of mode in the language or the app.

## Open decision

**Metric syntax.** Suggested: `metric g on polar = [[1, 0], [0, r^2]]`, next to the
existing `metric g on M`, which declares one without components. Step 4 needs it.
