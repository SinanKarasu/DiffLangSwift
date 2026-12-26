# A First Walk Through DiffLang

This tutorial introduces the working portion of DiffLang through one small
geometric document and one executable program. It uses only syntax exercised by
the current repository; future ideas are labeled explicitly.

## 1. Build the workbench

From the package directory:

```bash
swift build
swift test -Xswiftc -warnings-as-errors
```

The command-line tool is the quickest way to experiment. The macOS workbench
can be built separately:

```bash
./Scripts/build-workbench-app.sh debug
open .build/app/DiffLangWorkbench.app
```

## 2. Declare a manifold

Create a UTF-8 text file named `MyGeometry.dlgeo`:

```text
manifold M dimension n
```

Here `n` is a symbolic dimension. A concrete surface could instead begin:

```text
manifold S dimension 2
```

Check the file:

```bash
swift run difflangswift --check-geometry MyGeometry.dlgeo
```

For the symbolic example, the tool reports `M: Manifold<M, dim: n>`.

## 3. Put a point on the manifold

Append:

```text
point p ∈ M
```

If entering `∈` is inconvenient, use the exact ASCII equivalent:

```text
point p on M
```

This is the first example of a standing DiffLang rule: notation may vary, but
semantic identity does not.

Try moving the point declaration above the manifold declaration. The checker
will reject it because declarations are processed in source order. Restore the
working order before continuing.

## 4. Declare geometric objects

Add a metric, vector, covector, tensor, and scalar field:

```text
metric g on M
vector X at p
covector α at p
tensor T type (1,1) at p
scalar field f on M
```

The resulting file is:

```text
manifold M dimension n
point p ∈ M

metric g on M
vector X at p
covector α at p
tensor T type (1,1) at p
scalar field f on M
```

Run the checker again. Notice that it describes vectors and covectors as tensor
types. That is deliberate:

```text
Vector at p   = Tensor(1,0) at p
Covector at p = Tensor(0,1) at p
```

The type `(1,1)` means one contravariant slot and one covariant slot. It does
not mean “a matrix,” because an array of numbers does not by itself say how the
object transforms under a coordinate change.

As a useful failure, append this line:

```text
matrix A at p
```

The checker explains why the declaration is underspecified. Remove it after
observing the diagnostic.

## 5. Lower and raise with the metric

The metric converts a vector into a covector and a covector into a vector:

```text
let X♭ = ♭(g, X)
let α♯ = ♯(g, α)
```

The names `X♭` and `α♯` are ordinary Unicode identifiers. The operations can
also be written entirely in ASCII:

```text
let X_flat = flat(g, X)
let alpha_sharp = sharp(g, α)
```

Do not include both versions with the same binding name; duplicate declarations
are rejected.

Mathematically, `♭` and `♯` are inverse musical isomorphisms supplied by the
metric. They are not formatting decorations applied to a variable name.

## 6. Differentiate a scalar field

The differential of `f` at `p` is a covector:

```text
let df = d(f, p)
```

This construction needs no metric. It produces an element of `T*_p M`.

The gradient is metric-dependent:

```text
let gradf = ∇(g, f, p)
```

Its result belongs to `T_p M`. In this model the relationship is conceptually:

```text
let gradf = sharp(g, df)
```

DiffLang keeps those ideas separate because `df` is canonical while a gradient
depends on the chosen metric. The ASCII spellings are:

```text
let df_ascii = differential(f, p)
let gradf_ascii = grad(g, f, p)
```

## 7. Form a tensor product

Append a type query:

```text
:type α ⊗ X
```

The checker constructs a real tensor product. It does not perform pointwise
array multiplication. ASCII source can say:

```text
:type tensorProduct(α, X)
```

Both operands must belong to the same fiber. To see the invariant, add a second
point and vector:

```text
point q ∈ M
vector Y at q
:type pair(α, Y)
```

The final line fails even though `X` and `Y` have the same dimension: `α` lives
in `T*_p M`, whereas `Y` lives in `T_q M`. Delete the three experimental lines
to return to a valid document.

## 8. Run the complete geometric example

The repository contains the completed first document:

```bash
swift run difflangswift --check-geometry Examples/SpivakGeometry.dlgeo
```

Expected output begins with:

```text
DiffLang geometric type check
source=Examples/SpivakGeometry.dlgeo
M: Manifold<M, dim: n>
p: Point<M>
```

It then lists each declaration and inferred `let` binding, followed by the type
of the unbound `α ⊗ X` query.

## 9. Run a small program

The geometric dialect currently checks meaning but does not numerically
evaluate manifolds or tensors. The separate executable dialect proves that
DiffLang already has portable functions, subroutines, calls, and output.

Run:

```bash
swift run difflangswift --run Examples/Functions.dl
```

Expected transcript:

```text
square(12) = 144
DiffLang program complete.
```

Open the example to see its structure:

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

The function returns a value. The subroutine performs an action without being
used as an expression. `program main` is the default entry module.

Use `let` for ordinary mathematical names and `var` only for storage that an
algorithm actually changes:

```text
let I = identity(3)
var iteration = 0
iteration += 1
```

The first line creates a dense coordinate identity tensor and cannot be
reassigned. The second line explicitly opts into mutation. A bare assignment
does not introduce a new binding, so a misspelled name fails instead of
silently creating state.

To inspect the runtime-independent representation rather than execute it:

```bash
swift run difflangswift --emit-ir Examples/Functions.dl
```

The emitted JSON is the current versioned `DiffLangProgramIR`. Swift on every
supported Apple platform and Julia on macOS can lower from that contract
without being named in source.

## 10. Put geometry in a live document

The Authoring Lab recognizes a fenced `geometry` cell. A minimal `.dlmd`
document can contain:

````text
# My Geometry Notebook

The manuscript remains readable prose, with inline mathematics such as
\(df_p \in T_p^*M\).

```geometry
manifold M dimension n
point p ∈ M
metric g on M
vector X at p
let X♭ = ♭(g, X)
:type X♭
```
````

When the cell is run in the workbench, the reference adapter type-checks it and
returns the inferred bindings. A `difflang` fence runs the executable dialect;
a `julia` fence remains an optional macOS runtime cell. The document model does
not depend on either execution engine.

## 11. Exercises

### Exercise A: two metrics

Declare another metric `h` on `M`, then form `♭(h, X)`. Confirm that the result
is still a covector at `p`. The values could differ after numerical lowering,
but the types agree.

### Exercise B: tensor rank

Declare `R` with type `(1,3)` at `p`. Predict its rank before running the
checker. The answer is four: one contravariant plus three covariant slots.

### Exercise C: metric-free differentiation

Remove the metric declaration and the gradient line, leaving `d(f, p)`. It
still type-checks. Restore the gradient without restoring the metric and read
the unknown-variable diagnostic.

### Exercise D: ASCII-only source

Rewrite the complete example without `∈`, Greek identifiers, `⊗`, `♭`, `♯`, or
`∇`. The semantic result should be equivalent. One possible substitution set
is:

```text
on, alpha, tensorProduct, flat, sharp, differential, grad
```

Unicode is welcomed; it is not a portability tax.

The repository includes this completed variant as
`Examples/SpivakGeometryASCII.dlgeo`. Check it with:

```bash
swift run difflangswift --check-geometry Examples/SpivakGeometryASCII.dlgeo
```

## 12. Ask what may come next

An importing editor can ask the ANTLR front end for legal tokens at a cursor:

```swift
let syntax = DiffLangSyntaxService()
let source = "point p "
let result = syntax.legalFollowTokens(
    in: source,
    cursorUTF16Offset: source.utf16.count,
    as: .geometricDocument
)
```

The result offers both `on` and `∈`. After `point p ∈ ` it offers an identifier
placeholder, which the editor can enrich with declared manifolds such as `M`.
This distinction matters: ANTLR supplies syntactically legal token classes;
the semantic environment supplies type-appropriate names.

An Option-key palette is therefore a UI convention over a package API, not a
keyboard behavior embedded in the grammar. See `Docs/ANTLRFrontend.md` for the
editor recovery and integration details.

## 13. What is intentionally still missing

This tutorial does not pretend that DiffLang already has:

- source-level upper and lower indexed components;
- charts or coordinate changes;
- smooth maps, pullbacks, or pushforwards;
- connections, covariant derivatives, forms, or curvature;
- numerical evaluation of geometric declarations;
- general derivatives represented as linear maps; or
- one unified semantic lowering path for geometry and executable blocks.

Those are the next language experiments. The immediate next tutorial should be
written around indexed tensor notation only after that notation has a working
vertical slice and tests. Documentation should describe the language we can
run while design notes describe the language we are trying to discover.
