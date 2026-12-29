# Design decisions

Why DiffLang is the way it is, and what was considered. Read this first after time
away, or before contributing. Newest decisions go at the end of their section. When a
decision changes, keep the old entry, mark it replaced, and say why.

Each entry has a status:

- **Decided**: settled, and the code follows it unless the entry says otherwise.
- **Proposed**: the intended direction, not built yet.
- **Open**: needs a decision.

## The main rule

> Each step leaves one value of a known kind, or says clearly why there isn't one.

**Status:** proposed as the test for every new operator. The code does not follow it
everywhere yet; see "Operators on curves return maps".

It comes from four places that turned out to have the same idea:

- **A BASIC interpreter's stack.** `I=J=3` ran as push 3, pop into J, push, pop into I,
  push. No step needed to know what came next. When the statement ended, a last pop had
  to leave the stack empty, which was a free check that everything before it was right.
- **A Java call chain.** In `a.b().c().d()` each call leaves one value for the next, and
  its type decides what may follow. A `void` method breaks the chain at compile time.
- **Swift's assignment.** It returns `Void`, so `I = J = 3` does not compile. That keeps
  an accidental `=` out of conditions, where `if let` and `guard let` give it one clear
  meaning: go on only if there is a value.
- **Composition of maps.** `a.b().c().d()` is (d ∘ c ∘ b)(a).

Its consequences are the next five entries.

### Operators on curves return maps

**Status:** proposed, next to be built.

`velocity(γ)` should be a map, and `velocity(γ)(t)` its value, with `velocity(γ, t)` kept
as shorthand. Today `velocity`, `acceleration` and `unitTangent` need `t` at once and
give a vector at one point, so nothing can be built on them. That is why the circle
involute can be evaluated but has no formula, and why its `arcLength` fails. `speed`,
`curvature` and `torsion` already work without `t`.

**Test:** the involute's arc length comes out right with no special case for it.

Later, integrals become maps of their upper limit. Gray's clothoids need that.

### Families of curves are maps that return maps

**Status:** decided 2026-12-25, built.

`ellipse(a, b)(t)` was chosen over a separate kind of parameter. A member such as
`ellipse(3, 2)` is an ordinary map, so nothing else had to learn about families.

### A map on a chart can land anywhere

**Status:** decided 2026-12-28, built.

`map F on uv → E3 = coordinates(space, [...])` declares a map from a surface into space.
The chart carries the domain and its ranges, so nothing else has to. The other candidate
already worked: `map F(u: U, v: V) → E3` with two intervals. It was not chosen for
surfaces, because it is a map of two numbers: it cannot take a point given in another
chart. The new form can, once a transition is declared. MorphoVu's map editor writes it.

### Assignment is a statement

**Status:** decided.

In mathematics `=` states a definition or an equation. It does not produce a value to
pass along, so there is no `I=J=3`.

### Maps can be partial

**Status:** decided; checking at the door is proposed.

A chart covers part of a manifold, so polar coordinates of the origin do not exist. The
answer is a clear reason, never a number that looks right. The aim is to check once,
where a point enters, as `guard let` does, so that later steps can trust it.

### No chains and no visible stack

**Status:** decided.

The stack is the model underneath. On top is ordinary mathematical notation. A dot chain
suits one input, but in g(X, Y) neither field is the owner, and `X.g(Y)` hides that.

### Check kinds before running

**Status:** proposed.

A static check that each expression yields one value of a known kind, the equivalent of
the empty stack. Today `map f(t: Real) → E = ellipse(1, 2)` is accepted and fails only
when called.

## Scope

### Only manifolds

**Status:** decided 2026-12-25.

DiffLang will always be restricted to manifolds. SageMath's manifold package is the
pattern for the concepts. It is GPL, so only ideas are taken. No GPL scmutils code
either: operators are written from the mathematics. Gray's book on curves and surfaces
comes first, and a full differential geometry app later.

### Avoid bases

**Status:** decided.

A basis or a chart is never needed to state something, only to get numbers out. The
standing test is that a result is the same in two charts.

### The long-range goal: executable LaTeX without bases

**Status:** proposed, far off. It guides design and is not a current task.

Not all of LaTeX, only the reasonable part whose keywords have a mathematical meaning:
`\frac`, `^`, `_` and the like. Each new operator should therefore have a standard LaTeX
form. Anything else goes through the escape below.

### Numbers are computational for now

**Status:** decided 2026-12-25; hooks built.

See "Computational and exact numbers" in [The manifold framework](ManifoldFramework.md).

A possible way in, noted 2026-12-26: the `Numbers` target of HaskellWorkshop (MIT), a
Haskell interpreter by the same author. It holds unbounded integers and has no Haskell
in it, so an implementation of `GeometryArithmetic` could be built on it. It has no
fractions yet, which `1/3` needs. The library beneath it, NumberKit (Apache 2.0), should
offer a rational type; check that first. Roots and π would still need SymEngine's
symbolic form.

### Pictures come first

**Status:** the priority is decided 2026-12-26; the approach is proposed.

The main interest is rendering that helps people see tensors and what they do, with
projections, immersions and inversions. Language features that a picture needs next go
ahead of others.

Projections, immersions and inversions are all maps F, so one tool can serve them:
draw small circles on the source and carry them over by the differential dF. The
ellipses that result show the pullback metric. They stay circles where F is conformal,
as in inversion and stereographic projection, and keep their area where F preserves
area. `jacobian(F, [u, v])` already gives the numbers for a map of real parameters.

### One 3D scene, several sources

**Status:** proposed 2026-12-26. The scene and its first picture, projections of a sphere,
are built in MorphoVu on branch `tensor-pictures`; see `Docs/TensorPictures.md` there.

A 3D viewer for LaTeX diagrams, fed from TikZ3DLab, was suggested. That lab's result is
an SVG, which is already flattened: depth cannot be recovered from it. So the viewer
has to read the TikZ *source*, where the (x, y, z) coordinates still are.

The proposal is one small scene description of curves, arrows, surfaces and labels.
DiffLang maps and a TikZ reader both produce it. MorphoVu shows it in space, and it can
be written back as TikZ for a printed page. The TikZ reader covers a subset, and uses
the escape below for everything else.

Note that TikZ's `cos` and `sin` take degrees, while DiffLang's take radians.

## Reading source text

### The escape: "I have no idea what you're talking about"

**Status:** decided. The lexer has it; the separate colors are proposed.

A reader must be able to say that it does not understand, and carry on. The idea comes
from an earlier Java editor that colored BASIC while it was being typed. In DiffLang it
is the catch-all token `ERROR_CHARACTER`, the tokens for unclosed strings and comments,
and the `opaque` node. An opaque piece may be shown and stored, but never computed with.

Two cases should look different in the editor: an *error* that is probably unfinished
typing, and an *unknown* that the language has no meaning for.

### Block comments should nest

**Status:** proposed.

`/* ... */` does not nest in DiffLang today.

### Rescanning must match a full scan

**Status:** proposed, for when the editor rescans only what changed.

Comments that span lines were the hardest part of the Java editor: its record of them
went stale after a deletion. Remember for each line what state it ended in, and rescan
until that state stops changing.

**Test restarts, not only fresh starts.** A scan started at any line must give the same
tokens as a scan from the top. The parser generator PCCTS once had a bug of this kind.
On a new input stream it reset its lookahead index to zero, but the buffer is a ring and
its start had moved. It worked or crashed depending on how many tokens came before. The
fix was to start from the current position.

### One lexer, one table

**Status:** proposed.

The editor and the interpreter share the lexer, and one table maps a keyword to its
category, so that what is colored as valid is what runs.

## Open

- **Metric syntax.** `metric g on polar = [[1, 0], [0, r^2]]` is suggested.
- **When exact numbers arrive**, and whether the language or the app chooses the mode.
