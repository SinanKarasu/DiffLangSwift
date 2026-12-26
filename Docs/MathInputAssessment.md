# Math Input Assessment

## Purpose

This note evaluates the three local math-keyboard experiments found on
2026-09-08. It is an architectural inventory, not an instruction to import any
of them wholesale.

The central recommendation is to separate three concerns that the word
"keyboard" tends to collapse:

1. **input presentation** — keys, palettes, layers, search, hardware shortcuts;
2. **structural editing** — cursor positions, selections, placeholders, and
   reversible edits; and
3. **mathematical meaning** — tensor product, contraction, differential,
   musical isomorphisms, declarations, and types.

DiffLang should own the third concern. A reusable math-input package may own
the second. SwiftUI views should own the first.

## Material examined

### PyDE Keyboard Lab

Relevant files:

- `KeyboardLabView.swift`
- `MathKeyboardModels.swift`
- `MathUnicodeLayout.json`

The enclosing PyDE project uses the MIT license, with a separate PSF notice for
its CPython-derived initialization code. The keyboard source files themselves
do not contain a more specific notice.

This is primarily a **layout explorer**. It loads a JSON description from the
application bundle and can display four physical-keyboard layers: Default,
Shift, Option, and Option + Shift. Each layer has 60 key positions, of which 47
are mapped. The view offers:

- symbol, stacked-legend, and physical-key presentation modes;
- a layer picker;
- search that dims nonmatching keys without destroying keyboard geometry;
- a scalable board;
- a symbol shelf; and
- explanations and highlighting for dead-key sequences.

Those are useful discovery and teaching ideas. It is not yet an input engine:
keys are visual records, there is no document cursor, and there is no edit
transaction or semantic command.

The JSON says it models John Wickerson's MathUnicode macOS layout and links to
the original layout and a TeX Stack Exchange explanation. The mapping is
therefore not merely generic keyboard geometry. Before redistributing that
specific data, its provenance and reuse terms should be settled independently
of PyDE's license. We can safely learn from its interaction design without
copying the mapping.

One implementation detail should not survive: a label-only key obtains an ID
using `UUID()` each time its computed `id` is read. SwiftUI identity should be
stable and explicit in the layout data.

### MorphoVu Keyboard Lab

Relevant files:

- `KeyboardLabView.swift`
- `MathKeyboardModels.swift`
- `MathUnicodeLayout.json`

MorphoVu is MIT-licensed. Its keyboard JSON is byte-for-byte identical to the
PyDE copy, and its model differs only by two additional framework imports. The
view is the same laboratory adapted to MorphoVu's light/dark theme palette.

This is one experiment in two homes, not two competing designs. If retained,
it should eventually become one view backed by an independent layout model.
No files were changed during this audit because the MorphoVu worktree already
contains unrelated work in progress.

### MathKeyboardEngine.Swift

This is a Swift 5.7 package under the permissive BSD Zero Clause license. Its
latest local commit is version 1.0.0 from 2024-03-02. It builds with the current
toolchain, and all 176 tests pass.

Unlike the Keyboard Lab, this is a real **structured formula editor engine**.
Its strongest ideas are:

- a tree containing leaf, branching, ascending, descending, matrix, bracket,
  and placeholder structures;
- two-dimensional cursor movement through fractions, roots, powers, subscripts,
  and matrices;
- structural left/right selection;
- deletion rules that unwrap or traverse structures intelligibly;
- insertion that can encapsulate the current node, a selection, or the
  preceding number—for example, `/` can turn a preceding number into a
  numerator;
- separate edit-mode and view-mode LaTeX projections; and
- configurable parsing and physical-key behavior.

These behaviors are worth studying and reproducing behind a modern edit-command
API.

The package should not become DiffLang's AST or semantic IR:

- `KeyboardMemory` and its tree are a publicly mutable reference graph;
- cursor state, selection state, document structure, and rendering concerns
  are coupled;
- the tree is organized around LaTeX production rather than mathematical type
  or geometric meaning;
- some invalid internal states may intentionally call `fatalError`, controlled
  by global mutable policy;
- it cannot place the cursor from a tap on a rendered expression; and
- it predates strict Swift 6 concurrency and does not claim `Sendable` or actor
  isolation.

None of those facts diminish its value as a tested catalogue of editing
semantics. They do mean adaptation is preferable to making it foundational.

## Comparison

| Concern | PyDE / MorphoVu Keyboard Lab | MathKeyboardEngine | DiffLang need |
| --- | --- | --- | --- |
| Visual layout | Strong, data-driven physical layers | Deliberately UI-neutral | Palettes plus optional hardware overlay |
| Symbol discovery | Search, shelf, dead-key explanations | Supplied by client UI | Search by glyph, name, role, and type |
| Structured cursor | None | Strong 2D navigation | Needed for formulas and indexed tensors |
| Selection/editing | None | Strong structural operations | Transactional, undoable commands |
| Mathematical semantics | Raw output strings | LaTeX-oriented tree nodes | Stable operator IDs and typed nodes |
| Unicode | Rich mapping | Accepted as leaf content | One notation for semantic operations |
| ASCII fallback | Physical legends only | Configurable input | Must lower to the same operator IDs |
| LaTeX | Not an editor projection | Primary output format | Renderer, never canonical meaning |
| Concurrency | UI isolated with `@MainActor` | Mutable, unisolated classes | Immutable revisions and atomic commits |
| License | Enclosing projects MIT; mapping provenance unresolved | 0BSD | Keep every imported component permissive |

## Recommended architecture

The natural package boundary is a small, language-neutral structured-editing
library—provisionally `MathInputCore`—with an optional SwiftUI product. It
should not import DiffLangSwiftCore. DiffLang should adapt its commands and
nodes to that package, just as it adapts runtime sessions through
LanguageWorkbench.

```text
physical keyboard        searchable SwiftUI palette       handwriting later
        |                         |                              |
        +-------------------------+------------------------------+
                                  |
                           MathInputCommand
                    insert / wrap / move / select / erase
                                  |
                        immutable edit document
                         + structural cursor
                                  |
                       language-specific adapter
                                  |
                  DiffLang typed syntax / semantic IR
                       |          |          |
                    Unicode     ASCII      LaTeX
```

The key abstraction should resemble a semantic editing command, not a string:

```swift
enum MathInputCommand: Sendable {
    case insertSymbol(MathSymbolID)
    case insertIdentifier(String)
    case insertTemplate(MathTemplateID)
    case wrapSelection(MathTemplateID)
    case move(CursorDirection)
    case extendSelection(CursorDirection)
    case delete(CursorDirection)
}
```

`MathSymbolID` might identify `geometry.tensorProduct` while a notation table
offers `⊗`, `tensorProduct`, and `\\otimes`. The edit document can retain a
hole such as “right operand expected” without pretending that incomplete input
is valid semantic IR. Once a region is complete, the DiffLang adapter lowers it
to the same stable `SymbolID` already used by the parser and type checker.

## The ideas worth carrying forward

### 1. Search without rearrangement

The Keyboard Lab's best small interaction is that search dims irrelevant keys
without moving them. Spatial memory survives while a learner discovers a
symbol. DiffLang can improve the search vocabulary: `tensor`, `outer`,
`product`, `otimes`, and `⊗` should all find tensor product.

### 2. Dead keys as compositional modes

Dead keys need not imitate one historical macOS layout. They can become
discoverable, reversible modes:

- Greek-name mode;
- relation negation;
- arrows and maps;
- upper/lower index entry;
- accents and decorations; and
- musical isomorphisms.

The UI should visibly show the pending mode and available completions. Escape
or a second tap should cancel it. A mode must never silently mutate semantic
meaning.

### 3. Structural encapsulation

MathKeyboardEngine's encapsulation behavior is the strongest reusable concept.
Typing division after `x + 1`, for example, can offer to wrap the preceding
term or current selection as a numerator rather than insert a literal slash.
The same idea applies to:

- selecting two expressions and applying pairing;
- wrapping an expression in `d( , p)`;
- adding upper or lower index slots; and
- turning a tensor and repeated index pair into an explicit contraction.

Every transformation should be one undoable edit transaction.

### 4. Context-sensitive mathematical palettes

A conventional keyboard offers every glyph all the time. A typed workbench can
do better. When the cursor is in a tensor slot, the palette can prioritize
declared indices and variance controls. When a covector is expected, it can
offer `d`, `♭`, and declared covectors. When the source is incomplete or
ill-typed, these are suggestions—not restrictions—so the editor remains a
place to think.

### 5. A single command path for touch and hardware input

Virtual keys, hardware shortcuts, menu commands, and accessibility actions
should all dispatch the same `MathInputCommand`. This prevents the visual
keyboard from becoming a second parser and makes command behavior testable
without SwiftUI.

## Concurrency boundary

Input latency matters, but the keyboard does not need element-level numerical
concurrency. The editor should apply a small immutable transaction on the UI
actor, produce a new document revision, and schedule parsing/type checking away
from the UI. A result is published only if its source revision is still current,
matching `DiffLangAtomicSession`.

```text
key or gesture
    -> atomic edit at revision r + 1
    -> parse/type-check snapshot concurrently
    -> publish annotations iff r + 1 is still current
```

Heavy tensor evaluation stays completely outside the editor transaction.

## Licensing decision

DiffLang should remain MIT or similarly permissive, as intended. The 0BSD
MathKeyboardEngine can legally inform or contribute code to such a package.
If code is adapted, retain a clear provenance note even though 0BSD does not
require attribution.

The two local Keyboard Labs live in MIT projects, but their data explicitly
models an external MathUnicode layout. Do not copy that JSON into a published
package until the layout's terms are known. A fresh DiffLang palette expressed
in semantic operator IDs avoids both the uncertainty and the assumption that a
British physical keyboard is the universal shape of mathematical thought.

## Proposed first slice

Do not begin with a full keyboard. Begin with a small editor experiment that
can express the current tutorial:

1. a searchable palette for `∈`, `⊗`, `♭`, `♯`, `d`, and `∇`;
2. ASCII and hardware aliases for the same commands;
3. insertion of declaration and binary/unary templates with explicit holes;
4. left/right movement, structural selection, delete, and undo;
5. Unicode, ASCII, and LaTeX rendering of the same edit tree; and
6. lowering completed expressions into `SemanticNode` for live type feedback.

This is enough to test whether semantic input feels natural before committing
to a complete keyboard arrangement or importing an old editor architecture.
