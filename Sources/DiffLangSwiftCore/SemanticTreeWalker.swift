import Foundation

public struct SemanticApplication: Hashable, Sendable {
    public var symbol: SymbolID
    public var arguments: [SemanticNode]

    public init(symbol: SymbolID, arguments: [SemanticNode]) {
        self.symbol = symbol
        self.arguments = arguments
    }
}

public enum SemanticWalkStep: Hashable, Sendable {
    case argument(Int)
    case bindingBody
    case attributedValue
    case attribute(SymbolID)
}

public struct SemanticWalkContext: Hashable, Sendable {
    public var path: [SemanticWalkStep]

    public init(path: [SemanticWalkStep] = []) {
        self.path = path
    }

    public var depth: Int {
        path.count
    }

    public func appending(_ step: SemanticWalkStep) -> Self {
        Self(path: path + [step])
    }
}

public struct WalkedSemanticAttribute<Output: Sendable>: Sendable {
    public var key: SymbolID
    public var value: Output

    public init(key: SymbolID, value: Output) {
        self.key = key
        self.value = value
    }
}

public protocol SemanticPass: Sendable {
    associatedtype Output: Sendable

    func visitLiteral(
        _ literal: SemanticLiteral,
        context: SemanticWalkContext
    ) throws -> Output

    func visitVariable(
        _ variable: SemanticVariable,
        context: SemanticWalkContext
    ) throws -> Output

    func visitSymbol(
        _ symbol: SymbolID,
        context: SemanticWalkContext
    ) throws -> Output

    func visitApplication(
        _ application: SemanticApplication,
        arguments: [Output],
        context: SemanticWalkContext
    ) throws -> Output

    func visitBinding(
        binder: SymbolID,
        variables: [SemanticVariable],
        body: Output,
        context: SemanticWalkContext
    ) throws -> Output

    func visitAttribution(
        value: Output,
        attributes: [WalkedSemanticAttribute<Output>],
        context: SemanticWalkContext
    ) throws -> Output

    func visitOpaque(
        _ opaque: OpaqueSemanticNode,
        context: SemanticWalkContext
    ) throws -> Output
}

/// A single traversal implementation shared by every semantic pass.
public struct SemanticTreeWalker<Pass: SemanticPass>: Sendable {
    public var pass: Pass

    public init(pass: Pass) {
        self.pass = pass
    }

    public func walk(_ node: SemanticNode) throws -> Pass.Output {
        try walk(node, context: SemanticWalkContext())
    }

    private func walk(
        _ node: SemanticNode,
        context: SemanticWalkContext
    ) throws -> Pass.Output {
        switch node {
        case .literal(let literal):
            return try pass.visitLiteral(literal, context: context)

        case .variable(let variable):
            return try pass.visitVariable(variable, context: context)

        case .symbol(let symbol):
            return try pass.visitSymbol(symbol, context: context)

        case .application(let symbol, let childNodes):
            var childResults: [Pass.Output] = []
            childResults.reserveCapacity(childNodes.count)

            for (index, child) in childNodes.enumerated() {
                childResults.append(
                    try walk(
                        child,
                        context: context.appending(.argument(index))
                    )
                )
            }

            return try pass.visitApplication(
                SemanticApplication(symbol: symbol, arguments: childNodes),
                arguments: childResults,
                context: context
            )

        case .binding(let binder, let variables, let body):
            let walkedBody = try walk(
                body,
                context: context.appending(.bindingBody)
            )
            return try pass.visitBinding(
                binder: binder,
                variables: variables,
                body: walkedBody,
                context: context
            )

        case .attributed(let value, let attributes):
            let walkedValue = try walk(
                value,
                context: context.appending(.attributedValue)
            )
            var walkedAttributes: [WalkedSemanticAttribute<Pass.Output>] = []
            walkedAttributes.reserveCapacity(attributes.count)

            for attribute in attributes {
                let walkedAttribute = try walk(
                    attribute.value,
                    context: context.appending(.attribute(attribute.key))
                )
                walkedAttributes.append(
                    WalkedSemanticAttribute(
                        key: attribute.key,
                        value: walkedAttribute
                    )
                )
            }

            return try pass.visitAttribution(
                value: walkedValue,
                attributes: walkedAttributes,
                context: context
            )

        case .opaque(let opaque):
            return try pass.visitOpaque(opaque, context: context)
        }
    }
}

public struct OperatorHandler<Output: Sendable>: Sendable {
    private let body: @Sendable (
        _ application: SemanticApplication,
        _ arguments: [Output],
        _ context: SemanticWalkContext
    ) throws -> Output

    public init(
        _ body: @escaping @Sendable (
            _ application: SemanticApplication,
            _ arguments: [Output],
            _ context: SemanticWalkContext
        ) throws -> Output
    ) {
        self.body = body
    }

    public func callAsFunction(
        _ application: SemanticApplication,
        arguments: [Output],
        context: SemanticWalkContext
    ) throws -> Output {
        try body(application, arguments, context)
    }
}

/// Pass-local behavior keyed by stable semantic symbol identity.
public struct OperatorRegistry<Output: Sendable>: Sendable {
    private var handlers: [SymbolID: OperatorHandler<Output>] = [:]

    public init() {}

    public var symbols: Set<SymbolID> {
        Set(handlers.keys)
    }

    public mutating func register(
        _ symbol: SymbolID,
        handler: OperatorHandler<Output>
    ) {
        handlers[symbol] = handler
    }

    public mutating func register(
        _ symbol: SymbolID,
        _ body: @escaping @Sendable (
            _ application: SemanticApplication,
            _ arguments: [Output],
            _ context: SemanticWalkContext
        ) throws -> Output
    ) {
        register(symbol, handler: OperatorHandler(body))
    }

    public func handler(for symbol: SymbolID) -> OperatorHandler<Output>? {
        handlers[symbol]
    }
}
