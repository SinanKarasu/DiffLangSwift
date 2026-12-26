# DiffLang Geometric Dialect

## Foundational rule

A tensor is a geometric object. An array or matrix is one possible coordinate
representation of that object.

The geometric dialect therefore retains manifolds, points, fibers, variance,
tensor products, contractions, differentials, and metric duality in semantic
IR. Dense arrays, strides, loops, SIMD operations, Metal kernels, and Julia
arrays belong to later computational lowering.

## Rank convention

DiffLang follows this Spivak-oriented convention:

```text
Tensor(r,s)
       │ └─ s covariant (lower) slots
       └─── r contravariant (upper) slots
```

The semantic type retains the complete slot order as a variance array. The
`(r,s)` pair is a convenient count, not a replacement for slot identity.

The initial refinements are:

```text
Scalar at p       = Tensor(0,0) at p
Vector at p       = Tensor(1,0) at p = T_p M
Covector at p     = Tensor(0,1) at p = T*_p M
Metric field      = symmetric, nondegenerate Tensor(0,2) field
```

Computational `Tensor<Element, Shape>` remains available for already-lowered
dense data. It is intentionally a distinct semantic type.

## First source slice

`Examples/SpivakGeometry.dlgeo` is a type-checking experiment:

```text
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
```

Run it with:

```bash
swift run difflangswift --check-geometry Examples/SpivakGeometry.dlgeo
```

This narrow parser is layered beside the provisional BASIC-derived executable
parser. Keeping them separate prevents temporary legacy grammar decisions from
defining the eventual DiffLang language.

All bindings in the geometric dialect are currently `let` bindings. Mutable
storage is an executable concern; mathematical dependence and variation are
represented by fields, maps, curves, differentials, and parameters rather than
by `var`.

## Unicode is additive

Unicode and ASCII spellings lower to identical stable `SymbolID` values:

| Meaning | Unicode | ASCII |
| --- | --- | --- |
| tensor product | `α ⊗ X` | `tensorProduct(α, X)` |
| lower an index | `♭(g, X)` | `flat(g, X)` |
| raise an index | `♯(g, α)` | `sharp(g, α)` |
| differential at a point | `d(f, p)` | `differential(f, p)` |
| metric gradient | `∇(g, f, p)` | `geometricGradient(g, f, p)` or `grad(g, f, p)` |

Unicode is never a distinct backend operation. It is source notation resolved
by the operator catalog and expression parser.

## Geometric invariants

The first type-checking pass enforces:

1. geometric tensor product requires the same manifold, fiber, dimension, and
   scalar domain;
2. contraction names two distinct slots with opposite variance;
3. covector-vector pairing requires both operands to belong to the same fiber;
4. `flat` accepts a metric and tangent vector and returns a cotangent vector;
5. `sharp` accepts a metric and cotangent vector and returns a tangent vector;
6. `d(f,p)` accepts a scalar-valued function on the manifold containing `p` and
   returns an element of `T*_p M`;
7. `∇(g,f,p)` is metric-dependent and returns an element of `T_p M`; and
8. indexed products reject rank mismatches, variance mismatches, cross-manifold
   indices, same-variance contractions, and indices occurring more than twice.

An index is a scoped symbolic binder with a variance and optional space. It is
not an integer loop variable. A later surface parser will lower an expression
such as `T^i_j X^j` into explicit tensor product, permutation, and contraction.

`matrix` is intentionally rejected because the word alone does not state a
transformation law. A future declaration must distinguish a linear map,
bilinear form, geometric tensor, or explicitly coordinate-level dense matrix.

## Atomic access and concurrent computation

`DiffLangAtomicSession` is the narrow shared-state boundary. Actor isolation
makes these operations atomic:

- reading a program/binding/result snapshot;
- replacing a program;
- applying a binding transaction; and
- publishing a result.

Expensive computation is not performed on the actor. The intended flow is:

```text
atomic snapshot at revision r
            ↓
parse / type-check / contract / differentiate / execute concurrently
            ↓
atomic publish only if current revision is still r
```

`DiffLangSnapshotExecutor` demonstrates this with the portable reference
interpreter. Compare-and-swap publication prevents an old computation from
overwriting results after the user edits the document. This access policy sits
below semantic meaning: contraction does not prescribe actors, tasks, Metal,
Julia, or another execution mechanism.

The transaction boundary is the binding map or program revision, not every
scalar or tensor element. Element-level atomicity would impose coordination on
the numerical work without giving the document a useful consistent state.

## Current boundaries

This slice type-checks coordinate-free intent; it does not yet numerically
evaluate geometric objects. It also does not yet include:

- chart and coordinate declarations;
- surface parsing of raised/lowered indexed components;
- general smooth maps and pushforward/pullback;
- tensor fields as sections of explicit bundles;
- connections, covariant derivatives, forms, or curvature;
- symmetry-aware algebra beyond retaining the refinement; or
- geometric-to-computational lowering.

The next useful vertical slice is typed indexed notation. It should produce
explicit contraction IR and prove that free indices agree across an equation.
After that, charts can lower coordinate-free operations into dense tensors for
the Swift reference backend, Julia, or Metal without changing their meaning.
