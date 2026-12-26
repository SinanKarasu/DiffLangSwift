import Foundation

/// Versioned, serializable envelope for executable DiffLang programs.
///
/// Control flow and module structure are explicit here. Expressions remain
/// ``SemanticNode`` values so mathematical intent has one representation
/// across interpreters, renderers, Julia, and future backends.
public struct DiffLangProgramIR: Hashable, Codable, Sendable {
    public var formatVersion: Int
    public var sourceName: String?
    public var modules: [DiffLangModuleIR]

    public init(
        formatVersion: Int = 2,
        sourceName: String? = nil,
        modules: [DiffLangModuleIR]
    ) {
        self.formatVersion = formatVersion
        self.sourceName = sourceName
        self.modules = modules
    }

    public func module(named name: String) -> DiffLangModuleIR? {
        modules.first { $0.name.caseInsensitiveCompare(name) == .orderedSame }
    }
}

public struct DiffLangModuleIR: Hashable, Codable, Sendable {
    public var kind: ModuleKind
    public var name: String
    public var parameters: [String]
    public var body: [DiffLangStatementIR]
    public var source: SourceLocation

    public init(
        kind: ModuleKind,
        name: String,
        parameters: [String] = [],
        body: [DiffLangStatementIR] = [],
        source: SourceLocation = .unknown
    ) {
        self.kind = kind
        self.name = name
        self.parameters = parameters
        self.body = body
        self.source = source
    }
}

public indirect enum DiffLangStatementIR: Hashable, Codable, Sendable {
    case binding(
        name: String,
        mutability: DiffLangBindingMutability,
        value: SemanticNode,
        source: SourceLocation
    )
    case assignment(
        target: String,
        operation: String,
        value: SemanticNode,
        source: SourceLocation
    )
    case output(values: [SemanticNode], source: SourceLocation)
    case evaluate(value: SemanticNode, source: SourceLocation)
    case conditional(
        condition: SemanticNode,
        thenBody: [DiffLangStatementIR],
        elseBody: [DiffLangStatementIR],
        source: SourceLocation
    )
    case loop(
        variable: String,
        start: SemanticNode,
        end: SemanticNode,
        step: SemanticNode?,
        body: [DiffLangStatementIR],
        source: SourceLocation
    )
    case returnValue(SemanticNode?, source: SourceLocation)
    case unsupported(text: String, source: SourceLocation)

    public var source: SourceLocation {
        switch self {
        case .binding(_, _, _, let source),
             .assignment(_, _, _, let source),
             .output(_, let source),
             .evaluate(_, let source),
             .conditional(_, _, _, let source),
             .loop(_, _, _, _, _, let source),
             .returnValue(_, let source),
             .unsupported(_, let source):
            return source
        }
    }
}

/// Lowers the provisional parser AST into the versioned executable contract.
public struct ParserExecutableBridge: Sendable {
    public var semanticBridge: ParserSemanticBridge
    public var expressionParser: SemanticExpressionParser

    public init(configuration: SemanticBridgeConfiguration = .init()) {
        semanticBridge = ParserSemanticBridge(configuration: configuration)
        expressionParser = SemanticExpressionParser(
            bridgeConfiguration: configuration
        )
    }

    public func lower(_ program: ProgramUnit) -> DiffLangProgramIR {
        DiffLangProgramIR(
            sourceName: program.sourcePath,
            modules: program.modules.map(lower)
        )
    }

    public func lower(_ module: ModuleDecl) -> DiffLangModuleIR {
        DiffLangModuleIR(
            kind: module.kind,
            name: module.name,
            parameters: module.parameters,
            body: module.body.enumerated().map { index, statement in
                let source = index < module.statementLocations.count
                    ? module.statementLocations[index]
                    : module.location
                return lower(statement, source: source)
            },
            source: module.location
        )
    }

    public func lower(
        _ statement: Statement,
        source: SourceLocation = .unknown
    ) -> DiffLangStatementIR {
        switch statement {
        case .binding(let name, let mutability, let value):
            return .binding(
                name: name,
                mutability: mutability,
                value: lower(value),
                source: source
            )

        case .assignment(let target, let operation, let value):
            return .assignment(
                target: target,
                operation: operation,
                value: lower(value),
                source: source
            )

        case .print(let items):
            return .output(values: items.map(lower), source: source)

        case .call(let name, let arguments):
            return .evaluate(
                value: .application(
                    operator: semanticBridge.configuration.symbol(forCall: name),
                    arguments: arguments.map(lower)
                ),
                source: source
            )

        case .ifThen(let condition, let thenBody, let elseBody):
            return .conditional(
                condition: lower(condition),
                thenBody: thenBody.map { lower($0, source: source) },
                elseBody: elseBody.map { lower($0, source: source) },
                source: source
            )

        case .forLoop(let variable, let start, let end, let step, let body):
            return .loop(
                variable: variable,
                start: lower(start),
                end: lower(end),
                step: step.map(lower),
                body: body.map { lower($0, source: source) },
                source: source
            )

        case .raw(let text):
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.caseInsensitiveCompare("return") == .orderedSame {
                return .returnValue(nil, source: source)
            }
            if trimmed.lowercased().hasPrefix("return ") {
                return .returnValue(
                    lowerRawExpression(String(trimmed.dropFirst(7))),
                    source: source
                )
            }
            return .unsupported(text: trimmed, source: source)
        }
    }

    public func lower(_ expression: Expression) -> SemanticNode {
        switch expression {
        case .raw(let text):
            return lowerRawExpression(text)
        case .call(let name, let arguments):
            return .application(
                operator: semanticBridge.configuration.symbol(forCall: name),
                arguments: arguments.map(lower)
            )
        default:
            return semanticBridge.lower(expression)
        }
    }

    private func lowerRawExpression(_ source: String) -> SemanticNode {
        do {
            return try expressionParser.parse(source)
        } catch {
            return .opaque(
                OpaqueSemanticNode(
                    kind: "parser.invalid-expression",
                    payload: source
                )
            )
        }
    }
}

public extension SemanticNode {
    /// Backend-neutral dense tensor data for executable fixtures and generated
    /// IR. Surface syntax for tensor data can evolve independently.
    static func denseTensor(shape: [Int], elements: [Double]) -> Self {
        .application(
            operator: SemanticSymbols.denseTensor,
            arguments: [
                .application(
                    operator: SemanticSymbols.list,
                    arguments: shape.map(Self.integer)
                ),
                .application(
                    operator: SemanticSymbols.list,
                    arguments: elements.map(Self.real)
                )
            ]
        )
    }
}
