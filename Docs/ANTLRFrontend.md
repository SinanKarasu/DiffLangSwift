# DiffLang ANTLR Front End

The canonical numerical geometry entry, `geometryProgram`, now supports maps,
chart functions, distinct points/vectors, and source-mapped generated lowering.
See [Canonical geometry](CanonicalGeometry.md) for accepted decisions, examples,
and its explicit runtime/host boundaries. The older entry rules below retain
their compatibility behavior.

For proposed geometry syntax and open grammar decisions, see
[Grammar design notebook](GrammarDesignNotebook.md), started 2026-10-21.
Those proposals do not change the accepted grammar described here.

The first implemented chart slice is documented in
[Manifold and chart](ManifoldAndChart.md). The geometric ANTLR entry now accepts
`chart std on M coordinates (x, y, z in (0, ∞))`; its dedicated lowering API
and `--check-charts` command currently handle manifold/chart declarations only.

## Why this exists

DiffLang now has an ANTLR 4.13.2 syntax front end adapted through the reusable
`ANTLRLanguageKit` package.
It serves two related but distinct purposes:

1. define the accepted surface syntax in inspectable grammar files; and
2. answer editor questions about incomplete source, including which token
   classes may legally occur at a cursor.

This is deliberately a branch experiment. The existing semantic parsers and
runtime remain intact while the ANTLR parse tree earns its way into lowering.
ANTLR is now the syntax authority exposed to editors. Expression parse trees
also lower through `DiffLangANTLRSemanticLowerer` into source-mapped
`SemanticNode` values. Generated lowering does not yet replace the complete
geometric-document or executable-program construction paths.

## Grammar layout

- `Resources/Grammar/DiffLangLexer.g4` defines keywords, operators, literals,
  comments, and Unicode-aware identifiers.
- `Resources/Grammar/DiffLangIdentifiers.g4` supplies Unicode `ID_START` and
  `ID_CONTINUE` fragments adapted from the MIT-licensed ANTLR Python grammar.
- `Resources/Grammar/DiffLangParser.g4` defines three public conceptual entry
  rules: geometric document, executable program, and expression.
- `Sources/DiffLangSwiftCore/Generated/ANTLR` contains generated Swift checked
  into the package. Importers do not need Java or the ANTLR generator.
- `Packages/ANTLRLanguageKit` owns the language-neutral assessment, cursor,
  diagnostics, token-span, and runtime-serialization machinery.

The geometric and BASIC-derived executable slices share lexer and expression
rules, but they remain separate parser entry rules. This is intentional: common
spelling is not proof that the two source models already have one semantics.
The executable grammar distinguishes immutable `let` declarations, mutable
`var` declarations, and subsequent assignment. The geometric grammar accepts
only `let`; inspection uses the editor-style `:type` command.

## Regeneration

The runtime dependency and generator are pinned to ANTLR 4.13.2. Regenerate
after editing a `.g4` file:

```bash
./Scripts/generate-difflang-parser.sh
swift test -Xswiftc -warnings-as-errors
```

The script finds a Homebrew ANTLR installation or accepts an explicit jar:

```bash
ANTLR_JAR=/path/to/antlr-4.13.2-complete.jar \
  ./Scripts/generate-difflang-parser.sh
```

Generated files are post-processed only for Swift concurrency compatibility:
the runtime import is marked `@preconcurrency` and generated DFA arrays become
immutable bindings. The DFA objects themselves are runtime caches, so
`DiffLangSyntaxService` serializes only ANTLR access with a lock.

## Editor assessment

The package API intentionally has no AppKit or SwiftUI dependency:

```swift
let syntax = DiffLangSyntaxService()
let assessment = syntax.assess(source, as: .geometricDocument)
```

The result is one of:

- `empty`: no source yet;
- `complete`: ANTLR accepted the selected entry rule;
- `incomplete`: every diagnostic is an end-of-input condition; or
- `invalid`: at least one error occurs before the end.

Errors are collected rather than printed. An unterminated string or multiline
comment becomes an incomplete editor state, which is the modern form of the
Legacy Basic Interpreter's “quietly give up and return what you have” rule.
Block comments are currently non-nesting.

## Legal follow tokens

ANTLR does not emit a static human-friendly “follow rule” file for an arbitrary
cursor. It does expose the expected token set for the parser's current ATN
state and rule context. `DiffLangSyntaxService` turns that machinery into:

```swift
let result = syntax.legalFollowTokens(
    in: source,
    cursorUTF16Offset: selection.location,
    as: .geometricDocument
)
```

For example, after `point p ` the candidate set contains both `on` and `∈`.
After `point p ∈ ` it contains an identifier placeholder.

Internally, the service inserts a reserved private-use cursor marker into a
temporary source copy. The marker forces a controlled mismatch at exactly that
location, and the error listener asks ANTLR for the expected tokens there. The
original source is never modified. The public offset uses UTF-16 so an
`NSTextView` or `UITextView` selection can be passed directly; a cursor inside
a surrogate pair returns a diagnostic instead of trapping.

### Option-key integration

The package does not own keyboard policy. A MorphoVu or DiffLang editor can:

1. observe Option press (or an explicit completion command);
2. snapshot the source and UTF-16 selection location;
3. call `legalFollowTokens` away from the UI actor;
4. discard the result if the document revision changed; and
5. present the returned candidates in a palette or popover.

This is on-demand rather than reparsing solely because a modifier key changed.
Normal debounced assessment can still run after edits for diagnostics and
syntax coloring.

## Token spans and syntax coloring

`DiffLangSyntaxService.tokenize(_:)` now returns the generated lexer's visible
and hidden-channel tokens. Every token carries its ANTLR Unicode-scalar range
and an editor-native UTF-16 range, plus a language-supplied lexical kind such
as keyword, identifier, literal, operator, comment, or whitespace. This is the
stable input needed for syntax coloring without asking a SwiftUI/AppKit view to
understand ANTLR.

The generic package does not assign colors. An editor theme maps token kinds to
presentation, while the optional semantic provider can later refine an
identifier into a type, function, manifold, point, or other language concept.

## Grammar completion versus semantic completion

ANTLR can say that an identifier, integer, `on`, `∈`, `⊗`, or `)` is legal. It
cannot by itself know which declared manifolds, points, tensors, or functions
are type-correct in that position. Candidates with empty `insertText`, such as
`<identifier>`, are intentional extension points.

The editor should merge two sources:

```text
ANTLR expected tokens          semantic environment
keywords / punctuation   +     M, p, g, X, α, f, functions
                 \               /
                  ranked completion list
```

Later, the semantic side can filter or rank names by expected type without
making the grammar dependent on a mutable symbol table.

## Unicode policy and provenance

Keywords remain case-insensitive for compatibility. Identifiers follow the
Unicode start/continue tables used by TektonParsers, with `♭` and `♯` also
allowed as suffixes (`X♭`, `α♯`). Mathematical operators have native Unicode
tokens, including `∈`, `⊗`, `∇`, `♭`, `♯`, `≤`, `≥`, and `≠`; ASCII spellings
remain available where the language already defines them.

The identifier fragments were adapted from the ANTLR Python 3.13 grammar. Its
MIT notice is retained at `LICENSES/ANTLR-Python-grammar-MIT.txt`. The ANTLR
Swift runtime is consumed as the `Antlr4Static` product at version 4.13.2.

## Next migration steps

1. Extend generated lowering from expressions to geometric parse trees and
   `GeometricDocumentIR`, preserving the existing type checker.
2. Lower executable parse trees into `DiffLangProgramIR` and compare the result
   against the compatibility parser on the existing corpus.
3. Expose lexical tokens (including hidden-channel comments and whitespace) as
   stable editor spans for syntax coloring.
4. Merge grammar candidates with scoped semantic names and expected types.
5. Add an incremental document coordinator with revision-gated publication;
   do not put numerical computation or every tensor element behind the parser
   lock.

Only after equivalence tests pass should the ad-hoc source parsers be retired.
