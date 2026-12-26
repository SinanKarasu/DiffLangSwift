import Foundation

/// Configuration for the intentionally provisional parser-AST bridge.
///
/// Parser spellings can be remapped here while the parser and semantic model
/// evolve independently.
public struct SemanticBridgeConfiguration: Sendable {
    public var callSymbols: [String: SymbolID]
    public var unknownCallBase: String
    public var unknownCallDictionary: String

    public init(
        callSymbols: [String: SymbolID] = [
            "add": SemanticSymbols.arithmeticAdd,
            "+": SemanticSymbols.arithmeticAdd,
            "multiply": SemanticSymbols.arithmeticMultiply,
            "*": SemanticSymbols.arithmeticMultiply,
            "subtract": SemanticSymbols.arithmeticSubtract,
            "-": SemanticSymbols.arithmeticSubtract,
            "power": SemanticSymbols.arithmeticPower,
            "^": SemanticSymbols.arithmeticPower,
            "tensor.multiply": SemanticSymbols.tensorMultiply,
            "mean": SemanticSymbols.reductionMean,
            "gradient": SemanticSymbols.calculusGradient,
            "tensorProduct": SemanticSymbols.geometryTensorProduct,
            "otimes": SemanticSymbols.geometryTensorProduct,
            "⊗": SemanticSymbols.geometryTensorProduct,
            "contract": SemanticSymbols.geometryContraction,
            "pair": SemanticSymbols.geometryPairing,
            "flat": SemanticSymbols.geometryFlat,
            "♭": SemanticSymbols.geometryFlat,
            "sharp": SemanticSymbols.geometrySharp,
            "♯": SemanticSymbols.geometrySharp,
            "differential": SemanticSymbols.geometryDifferential,
            "d": SemanticSymbols.geometryDifferential,
            "geometricGradient": SemanticSymbols.geometryGradient,
            "grad": SemanticSymbols.geometryGradient,
            "∇": SemanticSymbols.geometryGradient,
            "sqrt": SemanticSymbols.elementarySquareRoot,
            "log": SemanticSymbols.elementaryLogarithm,
            "ln": SemanticSymbols.elementaryLogarithm,
            "abs": SemanticSymbols.elementaryAbsoluteValue,
            "gizmofy": SemanticSymbols.gizmofy
        ],
        unknownCallBase: String = "https://difflang.dev/cd",
        unknownCallDictionary: String = "user"
    ) {
        self.callSymbols = callSymbols
        self.unknownCallBase = unknownCallBase
        self.unknownCallDictionary = unknownCallDictionary
    }

    public func symbol(forCall name: String) -> SymbolID {
        if let configured = callSymbols[name] {
            return configured
        }
        if let configured = callSymbols.first(where: {
            $0.key.caseInsensitiveCompare(name) == .orderedSame
        })?.value {
            return configured
        }

        if let separator = name.firstIndex(of: ".") {
            let dictionary = String(name[..<separator])
            let symbolName = String(name[name.index(after: separator)...])
            if !dictionary.isEmpty, !symbolName.isEmpty {
                return SymbolID(
                    base: unknownCallBase,
                    dictionary: dictionary,
                    name: symbolName
                )
            }
        }

        return SymbolID(
            base: unknownCallBase,
            dictionary: unknownCallDictionary,
            name: name
        )
    }
}

/// Lowers the current parser AST into the extensible semantic tree.
///
/// This is a bridge, not a promise that the current parser model is the final
/// surface syntax model.
public struct ParserSemanticBridge: Sendable {
    public var configuration: SemanticBridgeConfiguration

    public init(configuration: SemanticBridgeConfiguration = .init()) {
        self.configuration = configuration
    }

    public func lower(_ program: ProgramUnit) -> SemanticNode {
        let lowered = SemanticNode.application(
            operator: SemanticSymbols.program,
            arguments: program.modules.map(lower)
        )

        guard let sourcePath = program.sourcePath else {
            return lowered
        }

        return .attributed(
            lowered,
            attributes: [
                SemanticAttribute(
                    key: SemanticSymbols.sourcePath,
                    value: .string(sourcePath)
                )
            ]
        )
    }

    public func lower(_ module: ModuleDecl) -> SemanticNode {
        .application(
            operator: SemanticSymbols.module,
            arguments: [
                .string(module.kind.rawValue),
                .string(module.name),
                .application(
                    operator: SemanticSymbols.list,
                    arguments: module.parameters.map(SemanticNode.variable)
                ),
                lowerSequence(module.body)
            ]
        )
    }

    public func lower(_ statement: Statement) -> SemanticNode {
        switch statement {
        case .binding(let name, let mutability, let value):
            return .application(
                operator: SemanticSymbols.binding,
                arguments: [
                    .variable(name),
                    .string(mutability.sourceKeyword),
                    lower(value)
                ]
            )

        case .assignment(let target, let op, let value):
            return .application(
                operator: SemanticSymbols.assignment,
                arguments: [
                    .variable(target),
                    .string(op),
                    lower(value)
                ]
            )

        case .print(let items):
            return .application(
                operator: SemanticSymbols.print,
                arguments: items.map(lower)
            )

        case .call(let name, let args):
            return .application(
                operator: configuration.symbol(forCall: name),
                arguments: args.map(lower)
            )

        case .ifThen(let condition, let thenBody, let elseBody):
            return .application(
                operator: SemanticSymbols.ifThen,
                arguments: [
                    lower(condition),
                    lowerSequence(thenBody),
                    lowerSequence(elseBody)
                ]
            )

        case .forLoop(let variable, let start, let end, let step, let body):
            return .application(
                operator: SemanticSymbols.forLoop,
                arguments: [
                    .variable(variable),
                    lower(start),
                    lower(end),
                    step.map(lower) ?? .symbol(SemanticSymbols.defaultStep),
                    lowerSequence(body)
                ]
            )

        case .raw(let text):
            return .opaque(
                OpaqueSemanticNode(
                    kind: "parser.raw-statement",
                    payload: text
                )
            )
        }
    }

    public func lower(_ expression: Expression) -> SemanticNode {
        switch expression {
        case .identifier(let name):
            return .variable(name)

        case .stringLiteral(let value):
            return .literal(.string(value))

        case .numberLiteral(let value):
            return .literal(.real(value))

        case .booleanLiteral(let value):
            return .literal(.boolean(value))

        case .call(let name, let args):
            return .application(
                operator: configuration.symbol(forCall: name),
                arguments: args.map(lower)
            )

        case .tensorLiteral(let tensor):
            let indices = tensor.indices.map { index in
                SemanticNode.application(
                    operator: SemanticSymbols.tensorIndex,
                    arguments: [
                        .string(index.symbol),
                        .string(index.variance.rawValue)
                    ]
                )
            }
            return .application(
                operator: SemanticSymbols.tensorLiteral,
                arguments: [
                    .string(tensor.symbol),
                    .application(
                        operator: SemanticSymbols.list,
                        arguments: indices
                    )
                ]
            )

        case .raw(let text):
            return .opaque(
                OpaqueSemanticNode(
                    kind: "parser.raw-expression",
                    payload: text
                )
            )
        }
    }

    private func lowerSequence(_ statements: [Statement]) -> SemanticNode {
        .application(
            operator: SemanticSymbols.sequence,
            arguments: statements.map(lower)
        )
    }
}
