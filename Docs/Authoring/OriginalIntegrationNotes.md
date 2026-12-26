# DiffLangSwift integration boundary

DiffLangSwift already has the correct semantic architecture for this authoring
system:

- a small closed `SemanticNode` structural kernel;
- stable `SymbolID` operator identity;
- existential `any SemanticOperator` definitions;
- pass-local `OperatorRegistry` handlers;
- a generic `SemanticTreeWalker`;
- an independent `LaTeXRenderingPass`.

The authoring lab should remain a separate package until its document model
settles. The eventual dependency direction should be:

```text
DiffLangAuthoringCore
        │
        ├── source-ranged Markdown/LaTeX document blocks
        └── CellEvaluator protocol

DiffLangSwiftCore
        │
        ├── DiffLang parser and semantic tree
        └── DiffLangCellEvaluator adapter

macOS/visionOS application
        │
        ├── source editor
        ├── KaTeX preview adapter
        └── optional JuliaKitCellEvaluator adapter
```

## Proposed DiffLang adapter

`DiffLangCellEvaluator` should:

1. receive the original fenced-cell source;
2. call `DiffLangDriver`;
3. retain parser diagnostics and the resulting `SemanticNode`;
4. execute an appropriate semantic pass;
5. return plain text, LaTeX, geometry-envelope JSON, or another declared MIME
   result.

The preview should continue rendering the author’s original math source. A
semantic pass can generate additional LaTeX for computed results, but should
not rewrite the manuscript input.

## What can move later

Good candidates for a shared package:

- `DocumentModel.swift`
- `MarkdownAuthoringParser.swift`
- `DocumentRendering.swift`
- `CellEvaluation.swift`

Platform-specific pieces should stay in the application:

- `NSTextView` source editor;
- `WKWebView`/KaTeX bridge;
- authoring toolbar;
- macOS app packaging.

This prevents the semantic language core from depending on WebKit while still
allowing DiffLang extensions to register new document renderers and executable
cell evaluators.
