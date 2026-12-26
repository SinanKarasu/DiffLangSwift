# Runtime adapter boundary

The former `DiffLangDev` application explored several valuable capabilities at
once: Cormorant, LispKit, Emmy, interactive consoles, macOS and visionOS views,
syntax coloring, command-line probing, and application packaging. It was a good
laboratory but a poor dependency boundary for a reusable mathematical package.

The consolidation preserves two different things in two different ways:

1. The complete implementation is retained in a separate repository, which is not
   published.
2. The reusable UI idea began as `RuntimeConsoleView` in
   `DiffLangExperimentalViews` and is now formalized by the sibling
   `LanguageWorkbench` package. External runtimes implement its neutral plugin
   contract without becoming dependencies of `DiffLangSwiftCore`.

## Intended layering

```text
DiffLangSwiftCore ───────────────┐
                                │
runtime or language dependency ─┤
                                ▼
                    LanguageWorkbenchPlugin
                                │
                                ▼
                    LanguageWorkbenchCore
                                │
                                ▼
                    LanguageWorkbenchViews
```

An engine-specific adapter should own serialization, actor isolation, lifecycle,
interrupt behavior, and conversion between runtime values and DiffLang semantic
values. The reusable view should not know which engine is underneath it.

`DiffLangWorkbenchPlugin` is the first executable adapter. See
`Docs/LanguageWorkbench.md` for its supported language slice and the debugger
extension plan.

## GPL boundary

Emmy is GPLv3. An early experiment with it is kept in a separate repository.

Neither `DiffLangSwift` nor its package products contain Emmy source code. A
future Emmy adapter must be an explicit, separately distributed integration and
must be evaluated under the GPL's requirements. This structural separation is
an engineering boundary, not legal advice.

## Turning an experiment into an adapter

Before promoting any implementation into an active adapter:

1. identify the smallest capability and its complete dependency/license graph;
2. write an adapter protocol test against a deterministic fake runtime;
3. isolate the actual runtime behind an actor or otherwise proven executor;
4. add the implementation in a separate package target or repository;
5. keep the semantic core and authoring core free of that dependency;
6. test cancellation, shutdown, malformed input, and result conversion;
7. document platform and distribution constraints.

This lets experiments remain available without allowing one runtime choice to
become the architecture of the whole workbench.
