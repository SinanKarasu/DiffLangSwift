# LanguageWorkbench integration

DiffLangSwift is the first executable client of the language-neutral
`LanguageWorkbench` package, kept in a sibling folder.

The package is intentionally outside DiffLangSwift. Scheme,
Lisp, a future Math IR evaluator, or another language can import the same
contract and views without depending on DiffLang.

## Boundary

```text
DiffLang source
    │
    ▼
DiffLangSwiftCore parser and source map
    │
    ▼
DiffLangWorkbenchPlugin
    │  LanguageWorkbenchPlugin
    ▼
LanguageWorkbenchCore
    │  analysis / run request / result / event vocabulary
    ▼
LanguageWorkbenchViews
    │
    ▼
DiffLangWorkbench macOS application
```

`LanguageWorkbenchCore` owns only concepts shared by small language tools:

- plugin identity and capability discovery;
- source positions and diagnostics;
- program-outline symbols;
- run requests and captured results;
- runtime events and inspected values.

The concrete plugin owns parsing, execution, cancellation checks, runtime
dependencies, value conversion, and licensing. The SwiftUI package does not
know what a DiffLang module or another language's statement is.

## Current executable DiffLang slice

The first adapter intentionally claims only what it implements:

- `program`, `function`, and `sub` modules;
- positional parameters and nested calls;
- `return` from functions;
- immutable `let`, mutable `var`, and checked `=`, `+=`, `-=`, `*=` assignment;
- numeric, string, and Boolean values;
- arithmetic, comparison, and short-circuit Boolean expressions;
- `print` captured by the in-app console;
- `sqrt`, `sin`, `cos`, `abs`, `pow`, `min`, `max`, and `identity` builtins;
- module, statement, variable, output, completion, and failure events;
- source-line diagnostics;
- cooperative interruption.

The draft grammar contains more syntax than this runtime executes. In
particular, block loops, general input, tensors, symbolic values, breakpoints,
stepping, and resumable call-stack inspection remain explicit future
capabilities. The plugin does not advertise them prematurely.

## What was learned from the earlier tools

An observer/event boundary is the right architecture: execution emits neutral
observations and the debugger remains outside the language engine.

Kelvin demonstrates the usefulness of keeping an editor, console, execution
log, outline, and completion state in one application. Its interpreter and
AppKit UI are not imported. LanguageWorkbench also avoids Kelvin's global
runtime and automatic execution on every edit; an explicit Run action makes
effects and stale results visible. Kelvin is MIT-licensed, but no Kelvin source
was copied into this implementation.

The existing `CodeView` package remains the preferred richer editor surface.
It currently has active uncommitted development and a newer platform floor, so
this integration does not modify or couple to it. Once that work stabilizes,
LanguageWorkbenchViews can accept a CodeView-backed editor surface without
changing the plugin contract.

## Try the vertical slice

Build and launch the application:

```bash
./Scripts/run-workbench-app.sh
```

The app opens on **DiffLang Workbench** with `Examples/Functions.dl` represented
by the built-in sample. Press **Run**. The program calls `square`, passes its
result to `announce`, captures console output, records runtime events, and
shows the program variables without opening Terminal.

The next debugger milestone should add a session protocol alongside the current
one-shot run request. That protocol should carry the same event vocabulary and
support `continue`, `step`, and `stop` commands. Breakpoint
matching belongs at the plugin boundary, not in the SwiftUI view.
