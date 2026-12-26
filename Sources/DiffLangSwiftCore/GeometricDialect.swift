import Foundation

public struct GeometricSourceBinding: Hashable, Codable, Sendable {
    public var name: String
    public var type: SemanticType
    public var source: SourceLocation

    public init(name: String, type: SemanticType, source: SourceLocation) {
        self.name = name
        self.type = type
        self.source = source
    }
}

public struct GeometricTypedExpression: Hashable, Codable, Sendable {
    public var binding: String?
    public var sourceText: String
    public var expression: SemanticNode
    public var inferredType: SemanticType
    public var source: SourceLocation

    public init(
        binding: String? = nil,
        sourceText: String,
        expression: SemanticNode,
        inferredType: SemanticType,
        source: SourceLocation
    ) {
        self.binding = binding
        self.sourceText = sourceText
        self.expression = expression
        self.inferredType = inferredType
        self.source = source
    }
}

/// A typed, coordinate-free geometric source document.
///
/// This is intentionally a narrow dialect layered beside the provisional
/// BASIC-derived parser. It lets the geometric language evolve without adding
/// manifold declarations as opaque statements in the executable parser.
public struct GeometricDocumentIR: Hashable, Codable, Sendable {
    public var sourceName: String?
    public var bindings: [GeometricSourceBinding]
    public var expressions: [GeometricTypedExpression]

    public init(
        sourceName: String? = nil,
        bindings: [GeometricSourceBinding] = [],
        expressions: [GeometricTypedExpression] = []
    ) {
        self.sourceName = sourceName
        self.bindings = bindings
        self.expressions = expressions
    }

    public var environment: SemanticTypeEnvironment {
        SemanticTypeEnvironment(
            variables: Dictionary(
                bindings.map { ($0.name, $0.type) },
                uniquingKeysWith: { _, newest in newest }
            )
        )
    }
}

public struct GeometricDialectError: Error, Hashable, Sendable {
    public var message: String
    public var source: SourceLocation

    public init(_ message: String, source: SourceLocation) {
        self.message = message
        self.source = source
    }
}

extension GeometricDialectError: LocalizedError {
    public var errorDescription: String? {
        "Line \(source.line): \(message)"
    }
}

/// Parses the first Spivak-oriented declaration and expression slice.
///
/// Accepted Unicode is additive: `point p ∈ M` and `point p on M` are
/// equivalent, as are the Unicode/ASCII operator aliases understood by
/// ``SemanticExpressionParser``.
public struct GeometricDialectParser: Sendable {
    public var expressionParser: SemanticExpressionParser

    public init(expressionParser: SemanticExpressionParser = .init()) {
        self.expressionParser = expressionParser
    }

    public func parse(
        _ source: String,
        sourceName: String? = nil
    ) throws -> GeometricDocumentIR {
        var bindings: [GeometricSourceBinding] = []
        var environment = SemanticTypeEnvironment()
        var expressions: [GeometricTypedExpression] = []

        for (offset, originalLine) in source.split(
            separator: "\n",
            omittingEmptySubsequences: false
        ).enumerated() {
            let location = SourceLocation(line: offset + 1, column: 1)
            let line = stripComment(String(originalLine))
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard !line.isEmpty else { continue }

            if let binding = try parseDeclaration(
                line,
                environment: environment,
                source: location
            ) {
                guard environment[binding.name] == nil else {
                    throw GeometricDialectError(
                        "The name '\(binding.name)' is already declared.",
                        source: location
                    )
                }
                environment[binding.name] = binding.type
                bindings.append(binding)
                continue
            }

            let expressionSource: String
            let bindingName: String?
            if line.hasPrefix("let ") {
                let assignment = String(line.dropFirst(4))
                guard let equals = assignment.firstIndex(of: "=") else {
                    throw GeometricDialectError(
                        "A let binding requires '='.",
                        source: location
                    )
                }
                let name = assignment[..<equals]
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                guard isIdentifier(name) else {
                    throw GeometricDialectError(
                        "Invalid binding name '\(name)'.",
                        source: location
                    )
                }
                bindingName = name
                expressionSource = assignment[assignment.index(after: equals)...]
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            } else if line.hasPrefix(":type ") {
                bindingName = nil
                expressionSource = String(line.dropFirst(6))
            } else {
                throw GeometricDialectError(
                    "Expected a geometric declaration, 'let', or ':type'.",
                    source: location
                )
            }

            do {
                let expression = try expressionParser.parse(expressionSource)
                let inferred = try SemanticTypeChecker(environment: environment)
                    .type(of: expression)
                expressions.append(
                    GeometricTypedExpression(
                        binding: bindingName,
                        sourceText: expressionSource,
                        expression: expression,
                        inferredType: inferred,
                        source: location
                    )
                )
                if let bindingName {
                    guard environment[bindingName] == nil else {
                        throw GeometricDialectError(
                            "The name '\(bindingName)' is already declared.",
                            source: location
                        )
                    }
                    environment[bindingName] = inferred
                    bindings.append(
                        GeometricSourceBinding(
                            name: bindingName,
                            type: inferred,
                            source: location
                        )
                    )
                }
            } catch let error as GeometricDialectError {
                throw error
            } catch {
                throw GeometricDialectError(
                    error.localizedDescription,
                    source: location
                )
            }
        }

        return GeometricDocumentIR(
            sourceName: sourceName,
            bindings: bindings,
            expressions: expressions
        )
    }

    private func parseDeclaration(
        _ line: String,
        environment: SemanticTypeEnvironment,
        source: SourceLocation
    ) throws -> GeometricSourceBinding? {
        let words = line.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        guard let keyword = words.first else { return nil }

        switch keyword {
        case "manifold":
            guard words.count == 4, words[2] == "dimension" else {
                throw GeometricDialectError(
                    "Use 'manifold M dimension n'.",
                    source: source
                )
            }
            let dimension = try parseDimension(words[3], source: source)
            return GeometricSourceBinding(
                name: words[1],
                type: .manifold(ManifoldType(name: words[1], dimension: dimension)),
                source: source
            )

        case "point":
            guard words.count == 4, words[2] == "on" || words[2] == "∈" else {
                throw GeometricDialectError(
                    "Use 'point p on M' or 'point p ∈ M'.",
                    source: source
                )
            }
            _ = try requireManifold(words[3], environment: environment, source: source)
            return GeometricSourceBinding(
                name: words[1],
                type: .point(manifold: words[3]),
                source: source
            )

        case "metric":
            guard words.count == 4, words[2] == "on" else {
                throw GeometricDialectError("Use 'metric g on M'.", source: source)
            }
            let manifold = try requireManifold(
                words[3],
                environment: environment,
                source: source
            )
            return GeometricSourceBinding(
                name: words[1],
                type: .metricField(on: manifold.name, dimension: manifold.dimension),
                source: source
            )

        case "vector", "covector":
            guard words.count == 4, words[2] == "at" else {
                throw GeometricDialectError(
                    "Use '\(keyword) X at p'.",
                    source: source
                )
            }
            let point = try requirePoint(
                words[3],
                environment: environment,
                source: source
            )
            let manifold = try requireManifold(
                point,
                environment: environment,
                source: source
            )
            let type: SemanticType = keyword == "vector"
                ? .tangentVector(on: point, dimension: manifold.dimension, at: words[3])
                : .cotangentVector(on: point, dimension: manifold.dimension, at: words[3])
            return GeometricSourceBinding(name: words[1], type: type, source: source)

        case "scalar":
            guard words.count == 5, words[1] == "field", words[3] == "on" else {
                throw GeometricDialectError(
                    "Use 'scalar field f on M'.",
                    source: source
                )
            }
            _ = try requireManifold(words[4], environment: environment, source: source)
            return GeometricSourceBinding(
                name: words[2],
                type: .function(
                    parameters: [.point(manifold: words[4])],
                    result: .float64
                ),
                source: source
            )

        case "tensor":
            return try parseTensorDeclaration(
                words,
                environment: environment,
                source: source
            )

        case "matrix":
            throw GeometricDialectError(
                "'matrix' is a coordinate representation. Declare a tensor, metric, or linear map with its geometric meaning.",
                source: source
            )

        default:
            return nil
        }
    }

    private func parseTensorDeclaration(
        _ words: [String],
        environment: SemanticTypeEnvironment,
        source: SourceLocation
    ) throws -> GeometricSourceBinding {
        guard words.count == 6, words[2] == "type", words[4] == "at" else {
            throw GeometricDialectError(
                "Use 'tensor T type (r,s) at p'.",
                source: source
            )
        }
        let ranks = words[3].trimmingCharacters(in: CharacterSet(charactersIn: "()"))
            .split(separator: ",")
        guard ranks.count == 2,
              let contravariant = Int(ranks[0]), contravariant >= 0,
              let covariant = Int(ranks[1]), covariant >= 0 else {
            throw GeometricDialectError(
                "Tensor type must contain nonnegative ranks '(r,s)'.",
                source: source
            )
        }
        let manifoldName = try requirePoint(
            words[5],
            environment: environment,
            source: source
        )
        let manifold = try requireManifold(
            manifoldName,
            environment: environment,
            source: source
        )
        return GeometricSourceBinding(
            name: words[1],
            type: .geometricTensor(
                GeometricTensorType(
                    manifold: manifold.name,
                    dimension: manifold.dimension,
                    location: .atPoint(words[5]),
                    variance: Array(repeating: .contravariant, count: contravariant)
                        + Array(repeating: .covariant, count: covariant)
                )
            ),
            source: source
        )
    }

    private func requireManifold(
        _ name: String,
        environment: SemanticTypeEnvironment,
        source: SourceLocation
    ) throws -> ManifoldType {
        guard case .manifold(let manifold) = environment[name] else {
            throw GeometricDialectError(
                "'\(name)' is not a declared manifold.",
                source: source
            )
        }
        return manifold
    }

    private func requirePoint(
        _ name: String,
        environment: SemanticTypeEnvironment,
        source: SourceLocation
    ) throws -> String {
        guard case .point(let manifold) = environment[name] else {
            throw GeometricDialectError(
                "'\(name)' is not a declared point.",
                source: source
            )
        }
        return manifold
    }

    private func parseDimension(
        _ text: String,
        source: SourceLocation
    ) throws -> TensorDimension {
        if let value = Int(text) {
            guard value >= 0 else {
                throw GeometricDialectError(
                    "A manifold dimension cannot be negative.",
                    source: source
                )
            }
            return .fixed(value)
        }
        guard isIdentifier(text) else {
            throw GeometricDialectError(
                "Invalid symbolic dimension '\(text)'.",
                source: source
            )
        }
        return .symbolic(text)
    }

    private func isIdentifier(_ text: String) -> Bool {
        guard let first = text.first, first.isLetter || first == "_" else { return false }
        return text.dropFirst().allSatisfy {
            $0.isLetter || $0.isNumber || $0 == "_" || $0 == "$"
                || $0 == "♭" || $0 == "♯"
        }
    }

    private func stripComment(_ line: String) -> String {
        guard let marker = line.range(of: "//") else { return line }
        return String(line[..<marker.lowerBound])
    }
}
