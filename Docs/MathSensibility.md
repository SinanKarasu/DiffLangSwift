# Math Sensibility

## Purpose

Math Sensibility is the deterministic analysis layer between DiffLang syntax
and a future prose-intent assistant. It does not ask a language model to decide
whether mathematics is true. It records what the parser knows, what semantic
passes can prove, and which assumptions remain obligations.

```text
source text
    |
ANTLR expression tree
    |
source-mapped SemanticNode
    |
type + domain + units + equivalence passes
    |
MathSensibilityReport
    |
editor diagnostics / future intent comparison
```

## Source-mapped lowering

`DiffLangANTLRSemanticLowerer` lowers the generated ANTLR expression tree into
the same `SemanticNode` representation used by renderers, interpreters, and the
type checker:

```swift
let lowered = try DiffLangANTLRSemanticLowerer().lowerExpression(
    "sqrt(x ^ 2) == x"
)
```

`LoweredSemanticExpression.sourceMap` maps a `SemanticNodePath` to both ANTLR's
Unicode-scalar offsets and editor-native UTF-16 offsets. Paths identify
occurrences rather than values, so the two occurrences of `x` in `x / x`
retain distinct ranges.

The lowerer first requires a complete ANTLR syntax assessment. Incomplete
editor input remains incomplete rather than being assigned speculative
mathematical meaning.

## Deterministic report

`MathSensibilityAnalyzer` currently combines four forms of evidence:

- semantic type checking;
- real-domain obligations such as nonzero divisors and positive logarithm
  arguments;
- rational-exponent dimensional analysis; and
- a first conditional-equivalence rule for `sqrt(x^2) == x`.

```swift
let analyzer = MathSensibilityAnalyzer(
    typeEnvironment: .init(variables: ["x": .real]),
    assumptions: [.nonnegative(.variable("x"))]
)
let report = analyzer.analyze(lowered)
```

The same pipeline is available for quick manual experiments:

```bash
swift run difflangswift --analyze-expression 'sqrt(x ^ 2) == x'
```

Every `SemanticDiagnostic` carries a stable code, severity, evidence class,
semantic path, and source span. An editor can therefore underline the precise
operand and explain whether a message came from syntax, types, domains, units,
equivalence, or a future inferred-intent pass.

`SemanticObligation` values are retained even when proven. This distinction is
important: an assumption does not suppress a warning invisibly; it discharges
a recorded mathematical condition.

Examples:

| Expression | Result |
| --- | --- |
| `1 / 0` | disproven nonzero-divisor obligation and error |
| `1 / x` | unresolved `x != 0` obligation |
| `sqrt(-1)` | disproven real-domain obligation |
| `sqrt(x ^ 2) == x` | conditional identity requiring `x >= 0` |
| `distance + duration` | incompatible dimensions when `L` and `T` are declared |
| `distance / duration` | inferred dimension `L T^-1` |
| `log(distance)` | logarithm requires a dimensionless argument |

## Intent boundary

A future Foundation Models adapter should receive a compact report plus nearby
prose and return typed intent such as "definition", "identity", "derivation",
or "solve". It may explain or rank deterministic findings, but it must not
change their evidence or mark an unresolved obligation as proven.

The next implementation steps are:

1. lower complete geometric documents through generated ANTLR visitors;
2. add document-level declarations and assumptions to the analysis context;
3. add symbolic normalization and numerical counterexample search;
4. publish revision-gated reports to the workbench editor; and
5. add the optional prose-intent adapter last.
