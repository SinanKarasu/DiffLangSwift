# Tensor Language Direction

This starting point is shaped to evolve toward a differential-geometry DSL with these concepts:

- Manifold declarations
- Tensor type declarations and index variance
- Metric/connection/curvature operators
- Coordinate/frame transforms
- Symbolic tensor contractions and covariant derivatives

Current parser behavior is intentionally shallow and permissive so language redesign can proceed without fighting strict legacy behavior.

## Current semantic foundation

The semantic core now has two deliberately separated layers:

- computational dense tensors with element and shape information; and
- coordinate-free geometric tensors with manifold, point/field location,
  variance signature, and structural refinement.

The first geometric vertical slice adds:

1. manifold and point types;
2. `Tensor(r,s)`, tangent-vector, cotangent-vector, and metric-field types;
3. tensor product, explicit contraction, pairing, flat, sharp, differential,
   and metric-gradient operators;
4. scoped Einstein index validation;
5. equivalent Unicode and ASCII notation; and
6. an actor-isolated snapshot/commit boundary for atomic access with heavy
   computation outside the actor.

See [`GeometricDialect.md`](GeometricDialect.md) and
`Examples/SpivakGeometry.dlgeo`.

The earlier computational slice retains:

1. stable operator identities for subtraction, power, tensor multiplication,
   reduction by mean, and gradient;
2. scalar, tensor, and function types;
3. fixed and symbolic tensor dimensions;
4. type rules for pointwise operations, rank-2/rank-1 and rank-2/rank-2
   multiplication, scalar reduction, and real Euclidean gradients; and
5. LaTeX rendering of the same semantic tree.

The current parser remains provisional, and the type checker intentionally supports
only the vocabulary required to prove the first least-squares tensor-gradient path.
No execution backend is selected by the semantic core.

## Suggested next phases

1. Parse indexed component syntax and lower Einstein contractions explicitly.
2. Preserve source ranges while lowering that syntax into `SemanticNode` values.
3. Add typed semantic attachments for complete and incomplete source regions.
4. Generalize dimension constraints beyond structural equality of fixed and symbolic
   dimensions.
5. Add charts, smooth maps, pullback/pushforward, and coordinate lowering.
6. Define lowering and capability contracts for execution backends without importing
   those backends into `DiffLangSwiftCore`.
