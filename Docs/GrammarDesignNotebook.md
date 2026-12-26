# DiffLang ANTLR grammar design notebook

Started 2026-10-21. These are candidate language decisions, not additions to the
accepted grammar. The checked-in `.g4` files remain authoritative for syntax
currently accepted by the ANTLR front end. Parsing, semantic lowering, and
execution are separate implementation milestones.

Update 2026-10-24: the first canonical map/point/vector implementation and the
accepted decisions are recorded in [Canonical geometry](CanonicalGeometry.md).
Examples below remain the original proposal; consult that record for runnable
spellings, including explicit chart arguments to `coordinates`.

## Starting point and purpose

The grammar began as that of a BASIC interpreter written in Java.

This history supplies experience with parsing, interactive editing, debugging,
and execution. It does not impose the inherited surface syntax on DiffLang.
Retain useful infrastructure and regression examples, while choosing new syntax
according to differential geometry, mathematical clarity, and live-document
authoring. Compatibility with the older language is not a design requirement
unless explicitly requested for a particular migration.

DiffLang should express differential geometry naturally enough to author
laboratories that follow Gray's book on curves and surfaces. Begin with curves from a one-dimensional parameter
manifold into Euclidean ℝ² and ℝ³, then extend to surface patches and general
manifolds. Use the existing typed semantic IR and ANTLR editor infrastructure.

Relevant sources:

- `Resources/Grammar/DiffLangLexer.g4` and `DiffLangParser.g4`.
- `Docs/ANTLRFrontend.md`, `GeometricDialect.md`, `LanguageReference.md`.

The grammar already has geometric-document, executable-program, and expression
entry rules. The geometric entry accepts manifold/point/metric/vector/covector/
tensor/scalar-field declarations, immutable bindings, and `:type`. Expressions
have function calls, arrays, and mathematical operators. Unicode identifiers,
hidden-channel comments, incomplete-source assessment, cursor queries, and
source spans are already provided. General smooth maps, chart declarations,
typed geometric function definitions, and their lowering remain design work.

## Separate syntax from mathematical validity

ANTLR determines whether a declaration, application, or operator expression is
well formed. Semantic analysis determines whether its names resolve, tangent
spaces agree, dimensions match, a map is regular, a metric is suitable, or a
curvature formula is defined. Backend selection belongs after these passes.

Keep grammar actions free of mutable symbol tables and numerical engines.
Use generated visitors to build source-mapped syntax/semantic nodes. A token
sequence with unknown names can parse successfully and receive precise semantic
diagnostics. A syntactically legal completion is not necessarily type-correct.

## Candidate source style for the first laboratory

This is illustrative proposed syntax; it is not runnable today:

```text
let E2 = Euclidean(2)
let E3 = Euclidean(3)
let I = openInterval(-10, 10)

map γ(t: I) -> E2 = coordinates(E2, [t, t^2])
let p = γ(1)
let Dγ = differential(γ, 1)
let Jγ = jacobian(γ, 1, cartesian(I), cartesian(E2))
let v = velocity(γ, 1)
let speedAt1 = speed(γ, 1)
let κ = curvature(γ, 1)

map helix(t: I) -> E3 = coordinates(E3, [cos(t), sin(t), t])
plot(γ, window = [-2, 2])
```

`t: I` above proposes a point parameter whose domain is I; it does not make an
interval a scalar storage type. Decide whether final annotations instead spell
this explicitly as `t: Point(I)` or use membership `t ∈ I`. Likewise, decide
whether a map's declared codomain names the manifold directly or a `Point(M)`
result type. Keep these choices consistent before implementation.

`coordinates` proposes an explicit point construction. Cartesian convenience
could later permit `[t, t^2]` when the codomain determines its interpretation.
It must not silently turn every array into a geometric vector or point.

Euclidean constructors provide a standard chart, metric, and connection. On a
general manifold, curvature must obtain an appropriate metric/connection from
explicit arguments or a declared geometric context; it cannot guess them.

Prefer explicit named operations first. Pretty notation such as `dγ`, `γ′`,
`TₚM`, or `∇` can be added once the associated operation and its arguments are
unambiguous. Existing spellings such as `d(f,p)` should retain their documented
meaning while smooth-map differentials are introduced by clear overload rules.

## Questions to settle in a small first proposal

| Topic | Suggested starting decision | Reason / unresolved point |
| --- | --- | --- |
| Binding | `let` immutable; `var` mutable computation state | A varying field or parameter is not a mutable binding. Preserve the existing distinction. |
| Maps | `map γ(t: I) -> E2 = expression` | Makes domain and codomain inspectable; settle point-parameter notation. |
| Functions | Ordinary functions and geometric maps share application | Decide whether `map` is a refined function declaration or separate syntax only. |
| Euclidean spaces | `Euclidean(2)` and `Euclidean(3)` | Do not assign `R^2` a special meaning while `^` is ordinary power. Unicode ℝ² can be a later notation. |
| Points/vectors | Explicit point construction and existing fiber declarations | Arrays, coordinates, points, and tangent vectors have distinct meanings. |
| Charts | Named chart values, explicit domain/codomain | First use standard charts; defer a full atlas declaration until a second chart is needed. |
| Type queries | Preserve `:type expression` as an interactive command | A type query is different from a Boolean predicate such as `isVector(x)`. |
| Equality | `=` defines/assigns; `==` compares | An equation object for solving requires explicit syntax/API, not automatic reinterpretation. |
| Backend | No required `sage`, `kelvin`, `julia`, or `metal` keywords | Route semantic operations through adapters; engine requests are optional execution policy. |
| Plotting | Ordinary typed request such as `plot(γ, ...)` | Shared mathematical values feed MorphoVu; plotting does not define a curve's meaning. |

## Lexical and precedence decisions

1. Unicode and ASCII spellings lower to the same operation identities. Preserve
   original spelling and source offsets for editing. Decide identifier
   normalization explicitly; avoid compatibility normalization that merges
   intentionally distinct mathematical symbols. Confusable-name diagnostics
   may be useful without automatically changing names.
2. The lexer is currently case-insensitive for keywords. Establish identifier
   case policy independently: `M` and `m`, or `X` and `x`, should remain capable
   of denoting different mathematical objects. Test the semantic name resolver,
   rather than inferring its behavior from the lexer option.
3. Reserve only structural keywords. Keep curvature, Jacobian, pullback, metric
   constructors, and most operations in a semantic function/operator registry.
4. Current `powerExpression: unaryExpression (POW powerExpression)?` makes
   unary minus bind before power. Proposed mathematical behavior is
   `-x^2 = -(x^2)`, `2^-3 = 2^(-3)`, and `x^y^z = x^(y^z)`.
   Record these examples before changing the grammar/lowering together.
5. Add named arguments only after resolving `=` inside call argument lists.
   The example `window = ...` currently has no corresponding argument rule.
6. `:` currently separates statements and introduces `:type`. Typed parameters
   and declarations add a third role. Prefer newline/semicolon separators for
   new geometric syntax and confine interactive commands to a clear entry rule;
   evaluate compatibility before removing the inherited colon separator.
7. Define multiline continuation inside parentheses/brackets and after selected
   operators. EOL currently remains a visible token, so multiline expressions
   need an explicit policy. Do not hide every newline and lose statement bounds.
8. Start with explicit parentheses for function application. Delay implicit
   multiplication and juxtaposition: `f x`, `xy`, and `2sin(t)` complicate both
   identifier interpretation and useful completion.
9. Choose tuple/vector/array literals and interval constructors deliberately.
   An interval `(a,b)` must not accidentally become an ordinary tuple; a plotting
   window `[a,b]` above is an ordinary two-element value interpreted by the API.
10. Preserve comments and whitespace on hidden channels. Assess unterminated
    comments/strings quietly. Decide nesting independently; current block
    comments are non-nesting. Recovery must always consume input or terminate.

## Sketch of grammar structure to explore

The following is organizational pseudocode, not a complete ANTLR grammar:

```text
geometryUnit       : separators? geometryItem (separators geometryItem)* ... EOF;
geometryItem       : declaration | binding | mapDefinition | expressionStatement;
mapDefinition      : MAP name '(' parameterList? ')' ARROW codomain '=' expression;
typedParameter     : name ':' domainOrType;
callArgument       : namedArgument | expression;
namedArgument      : name '=' expression;
typeExpression     : namedType | parameterizedType;
expression         : ... postfixExpression ...;
postfixExpression  : primaryExpression (callSuffix | indexSuffix)*;
```

Use separate lexer and parser grammars as today. A postfix rule can later allow
calling a returned function and indexing a computed value, instead of limiting
calls and indexing to a bare identifier. Support zero-argument calls explicitly;
the present `argumentList` requires at least one argument.

Do not make tensor superscripts/subscripts compete blindly with powers and
array indexing. Initially expose `tensorProduct`, `contract`, `components`,
and `pair`; design indexed notation with explicit slot variance, binder scopes,
and a semantic lowering example before introducing abbreviated forms.

## Manuscript and editor boundaries

`.dlmd` remains Markdown with mathematical prose and fenced executable cells.
The document parser identifies fences and maps cell-local spans into document
positions. The DiffLang grammar consumes the content of a `difflang` fence,
not arbitrary prose or LaTeX. A `julia` fence belongs to its own adapter.

Use one grammar authority for parsing, token coloring, and expected-token
completion. Combine it with semantic scope/type information for useful names.
Tolerant editor recovery can preserve partial syntax; execution requires a
complete validated region. Stable cell IDs and source revisions connect future
gutters and breakpoints to the appropriate runtime session.

## Engine boundaries and a practical next step

DiffLang must express the same curve with native Swift, KelvinCore, optional
SageMath on a paired Mac, or a verified Dr.Jit path. ManifoldCore handles mesh/
solid operations; it does not determine the mathematical source grammar.
Remote execution preserves assumptions, source revision, and result provenance.

Next, agree on one short circle/parabola/helix source corpus, then implement
map declarations, point construction, application, and differential/Jacobian
requests on an experimental branch. Check ASCII/Unicode equivalence, operator
precedence, incomplete map definitions, multiline expressions, unknown names,
dimension mismatches, and zero-speed diagnostics. Extend generated visitors
alongside syntax; a successful ANTLR parse alone is not executable geometry.

Retain the existing executable dialect as a regression fixture while this
surface develops. The BASIC inheritance supplies working examples, not a
requirement to preserve GOTO/GOSUB, string-variable suffixes, or old block syntax
in the eventual geometric language.
