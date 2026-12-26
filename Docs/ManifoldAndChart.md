# First manifold and chart program

Implemented 2026-10-23, beginning with a SageMath tutorial notebook,
`DGTutorial1YT.ipynb`.

Update 2026-10-24: map definitions and chart functions now execute through the
[canonical geometry program](CanonicalGeometry.md). This page records the
earlier declaration-only API, which remains available as `--check-charts`.

```text
manifold M dimension 3
chart std on M coordinates (x, y, z in (0, ∞))
```

Run the supplied example:

```bash
swift run difflangswift --check-charts Examples/ManifoldAndChart.dlgeo
```

The command prints the lowered declaration document as JSON. Swift clients use
`try ManifoldChartParser().parse(source)`, returning `ManifoldChartDocument`.
Its manifold and chart values are Codable, Hashable, and Sendable.

## Meaning

`M` declares a real smooth manifold of dimension 3; it does not automatically
select a Euclidean metric. `std` declares a chart on M with three ordered real
coordinates. Unrestricted coordinates span the real line. A restriction such as
`z in (0, ∞)` declares an open coordinate range, matching the notebook's positive
z restriction. The chart is declared on M itself in this first slice; named
proper open subsets and restricted charts are later work. The declaration
records chart structure; it does not prove compatibility with other charts.

Multiple charts can be declared on the same manifold. Coordinate symbols are
local to each chart and can recur in other charts. They are not injected into
the existing global expression environment. Manifold and chart names share a
declaration namespace and remain case-sensitive.

Finite integer/decimal/scientific bounds and `∞`/`infinity` are supported, with
optional signs. Missing endpoint values in the JSON mean negative infinity for
the lower endpoint and positive infinity for the upper endpoint. Only open,
nonempty intervals are accepted. Symbolic bounds such as `2*pi` are deferred.

The new lowerer requires positive concrete dimensions; the existing geometric
dialect still has its broader symbolic-dimension declarations. It rejects
unknown/forward manifold references, duplicate declarations, duplicate chart
coordinates, coordinate-count mismatches, reversed/empty ranges, and numeric
overflow. Source line/column is retained for chart declarations and errors.

## Integration boundary

The shared ANTLR geometric entry recognizes chart syntax, including incomplete
editor input. `ManifoldChartParser` lowers the manifold/chart subset directly
from the generated parse tree using the shared ANTLR runtime lock. It rejects
other geometric statements explicitly. `--check-geometry` and the current
authoring adapter retain their older semantic parser, so use `--check-charts`
for this example. Unifying these paths is a subsequent migration step.

## Resume tomorrow

1. Review this source spelling against the notebook and math-keyboard templates.
2. Add a chart-scoped coordinate function, beginning with x + y² + z³.
3. Introduce the open subset and chart restriction, preserving explicit OR in
   `y ≠ 0 or x < 0`.
4. Add transition maps and inverse-branch obligations before claiming inverse
   verification, then connect the typed requests to Sage on the Mac.

No Sage process is launched by this declaration checker. The notebook remains
unchanged. The initial source, JSON round trip, semantic rejections, and
unfinished-chart editor state have automated coverage.
