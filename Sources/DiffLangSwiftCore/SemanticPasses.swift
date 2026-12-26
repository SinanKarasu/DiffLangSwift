import Foundation

public struct LaTeXRenderingPass: SemanticPass {
    public typealias Output = String

    public var operators: OperatorRegistry<String>

    public init(operators: OperatorRegistry<String> = .latexDefaults()) {
        self.operators = operators
    }

    public func visitLiteral(
        _ literal: SemanticLiteral,
        context: SemanticWalkContext
    ) throws -> String {
        switch literal {
        case .boolean(let value):
            return value ? #"\mathrm{true}"# : #"\mathrm{false}"#
        case .integer(let value):
            return value
        case .real(let value):
            return renderNumber(value)
        case .string(let value):
            return #"\text{\#(escapeText(value))}"#
        }
    }

    public func visitVariable(
        _ variable: SemanticVariable,
        context: SemanticWalkContext
    ) throws -> String {
        escapeIdentifier(variable.name)
    }

    public func visitSymbol(
        _ symbol: SymbolID,
        context: SemanticWalkContext
    ) throws -> String {
        #"\operatorname{\#(escapeIdentifier(symbol.name))}"#
    }

    public func visitApplication(
        _ application: SemanticApplication,
        arguments: [String],
        context: SemanticWalkContext
    ) throws -> String {
        if let handler = operators.handler(for: application.symbol) {
            return try handler(
                application,
                arguments: arguments,
                context: context
            )
        }

        let renderedArguments = arguments.joined(separator: ", ")
        return #"\operatorname{\#(escapeIdentifier(application.symbol.name))}\left(\#(renderedArguments)\right)"#
    }

    public func visitBinding(
        binder: SymbolID,
        variables: [SemanticVariable],
        body: String,
        context: SemanticWalkContext
    ) throws -> String {
        let renderedVariables = variables
            .map { escapeIdentifier($0.name) }
            .joined(separator: ", ")
        return #"\operatorname{\#(escapeIdentifier(binder.name))}_{\#(renderedVariables)}\left(\#(body)\right)"#
    }

    public func visitAttribution(
        value: String,
        attributes: [WalkedSemanticAttribute<String>],
        context: SemanticWalkContext
    ) throws -> String {
        value
    }

    public func visitOpaque(
        _ opaque: OpaqueSemanticNode,
        context: SemanticWalkContext
    ) throws -> String {
        #"\operatorname{opaque}\left(\text{\#(escapeText(opaque.payload))}\right)"#
    }

    private func renderNumber(_ value: Double) -> String {
        if value.rounded() == value {
            return String(format: "%.0f", value)
        }
        return String(value)
    }

    private func escapeIdentifier(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: #"\backslash "#)
            .replacingOccurrences(of: "_", with: #"\_"#)
            .replacingOccurrences(of: "#", with: "\\#")
    }

    private func escapeText(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: #"\textbackslash{}"#)
            .replacingOccurrences(of: "{", with: #"\{"#)
            .replacingOccurrences(of: "}", with: #"\}"#)
            .replacingOccurrences(of: "_", with: #"\_"#)
            .replacingOccurrences(of: "#", with: "\\#")
            .replacingOccurrences(of: "%", with: #"\%"#)
            .replacingOccurrences(of: "&", with: #"\&"#)
    }
}

public extension OperatorRegistry where Output == String {
    static func latexDefaults() -> Self {
        var registry = Self()

        registry.register(SemanticSymbols.arithmeticAdd) { application, arguments, _ in
            guard arguments.count >= 2 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .minimum(2),
                    actual: arguments.count
                )
            }
            return arguments.joined(separator: " + ")
        }

        registry.register(SemanticSymbols.arithmeticMultiply) { application, arguments, _ in
            guard arguments.count >= 2 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .minimum(2),
                    actual: arguments.count
                )
            }
            return arguments.joined(separator: #" \cdot "#)
        }

        registry.register(SemanticSymbols.arithmeticSubtract) { application, arguments, _ in
            guard arguments.count == 2 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(2),
                    actual: arguments.count
                )
            }
            return #"\left(\#(arguments[0]) - \#(arguments[1])\right)"#
        }

        registry.register(SemanticSymbols.arithmeticPower) { application, arguments, _ in
            guard arguments.count == 2 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(2),
                    actual: arguments.count
                )
            }
            return #"\left(\#(arguments[0])\right)^{\#(arguments[1])}"#
        }

        registry.register(SemanticSymbols.tensorMultiply) { application, arguments, _ in
            guard arguments.count == 2 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(2),
                    actual: arguments.count
                )
            }
            return #"\#(arguments[0]) \, \#(arguments[1])"#
        }

        registry.register(SemanticSymbols.reductionMean) { application, arguments, _ in
            guard arguments.count == 1, let argument = arguments.first else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(1),
                    actual: arguments.count
                )
            }
            return #"\operatorname{mean}\left(\#(argument)\right)"#
        }

        registry.register(SemanticSymbols.calculusGradient) { application, arguments, _ in
            guard arguments.count == 2 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(2),
                    actual: arguments.count
                )
            }
            return #"\nabla_{\#(arguments[0])}\, \#(arguments[1])"#
        }

        registry.register(SemanticSymbols.geometryTensorProduct) { application, arguments, _ in
            guard arguments.count == 2 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(2),
                    actual: arguments.count
                )
            }
            return #"\#(arguments[0]) \otimes \#(arguments[1])"#
        }

        registry.register(SemanticSymbols.geometryContraction) { application, arguments, _ in
            guard arguments.count == 3 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(3),
                    actual: arguments.count
                )
            }
            return #"\operatorname{contract}_{\#(arguments[1]),\#(arguments[2])}\left(\#(arguments[0])\right)"#
        }

        registry.register(SemanticSymbols.geometryPairing) { application, arguments, _ in
            guard arguments.count == 2 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(2),
                    actual: arguments.count
                )
            }
            return #"\left\langle \#(arguments[0]), \#(arguments[1]) \right\rangle"#
        }

        registry.register(SemanticSymbols.geometryFlat) { application, arguments, _ in
            guard arguments.count == 2 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(2),
                    actual: arguments.count
                )
            }
            return #"\left(\#(arguments[1])\right)^{\flat}_{\#(arguments[0])}"#
        }

        registry.register(SemanticSymbols.geometrySharp) { application, arguments, _ in
            guard arguments.count == 2 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(2),
                    actual: arguments.count
                )
            }
            return #"\left(\#(arguments[1])\right)^{\sharp}_{\#(arguments[0])}"#
        }

        registry.register(SemanticSymbols.geometryDifferential) { application, arguments, _ in
            guard arguments.count == 2 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(2),
                    actual: arguments.count
                )
            }
            return #"\left.\mathrm{d}\#(arguments[0])\right|_{\#(arguments[1])}"#
        }

        registry.register(SemanticSymbols.geometryGradient) { application, arguments, _ in
            guard arguments.count == 3 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(3),
                    actual: arguments.count
                )
            }
            return #"\left.\operatorname{grad}_{\#(arguments[0])}\#(arguments[1])\right|_{\#(arguments[2])}"#
        }

        registry.register(SemanticSymbols.gizmofy) { application, arguments, _ in
            guard arguments.count == 1, let argument = arguments.first else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(1),
                    actual: arguments.count
                )
            }
            return #"\operatorname{gizmofy}\left(\#(argument)\right)"#
        }

        return registry
    }
}

public struct NumericEvaluationPass: SemanticPass {
    public typealias Output = Double

    public var operators: OperatorRegistry<Double>
    public var variables: [String: Double]

    public init(
        operators: OperatorRegistry<Double>,
        variables: [String: Double] = [:]
    ) {
        self.operators = operators
        self.variables = variables
    }

    public func visitLiteral(
        _ literal: SemanticLiteral,
        context: SemanticWalkContext
    ) throws -> Double {
        switch literal {
        case .integer(let value):
            guard let result = Double(value) else {
                throw SemanticArchitectureError.unsupportedNode(
                    pass: "numeric evaluator",
                    description: "integer literal \(value)"
                )
            }
            return result
        case .real(let value):
            return value
        case .boolean, .string:
            throw SemanticArchitectureError.unsupportedNode(
                pass: "numeric evaluator",
                description: "non-numeric literal"
            )
        }
    }

    public func visitVariable(
        _ variable: SemanticVariable,
        context: SemanticWalkContext
    ) throws -> Double {
        guard let value = variables[variable.name] else {
            throw SemanticArchitectureError.unknownVariable(variable.name)
        }
        return value
    }

    public func visitSymbol(
        _ symbol: SymbolID,
        context: SemanticWalkContext
    ) throws -> Double {
        throw SemanticArchitectureError.unsupportedNode(
            pass: "numeric evaluator",
            description: "bare symbol \(symbol)"
        )
    }

    public func visitApplication(
        _ application: SemanticApplication,
        arguments: [Double],
        context: SemanticWalkContext
    ) throws -> Double {
        guard let handler = operators.handler(for: application.symbol) else {
            throw SemanticArchitectureError.unhandledOperator(
                pass: "numeric evaluator",
                symbol: application.symbol
            )
        }
        return try handler(
            application,
            arguments: arguments,
            context: context
        )
    }

    public func visitBinding(
        binder: SymbolID,
        variables: [SemanticVariable],
        body: Double,
        context: SemanticWalkContext
    ) throws -> Double {
        throw SemanticArchitectureError.unsupportedNode(
            pass: "numeric evaluator",
            description: "binding \(binder)"
        )
    }

    public func visitAttribution(
        value: Double,
        attributes: [WalkedSemanticAttribute<Double>],
        context: SemanticWalkContext
    ) throws -> Double {
        value
    }

    public func visitOpaque(
        _ opaque: OpaqueSemanticNode,
        context: SemanticWalkContext
    ) throws -> Double {
        throw SemanticArchitectureError.unsupportedNode(
            pass: "numeric evaluator",
            description: "opaque node \(opaque.kind)"
        )
    }
}

public extension OperatorRegistry where Output == Double {
    static func numericDefaults(
        gizmofication: @escaping @Sendable (Double) throws -> Double
    ) -> Self {
        var registry = Self()

        registry.register(SemanticSymbols.arithmeticAdd) { application, arguments, _ in
            guard arguments.count >= 2 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .minimum(2),
                    actual: arguments.count
                )
            }
            return arguments.reduce(0, +)
        }

        registry.register(SemanticSymbols.arithmeticMultiply) { application, arguments, _ in
            guard arguments.count >= 2 else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .minimum(2),
                    actual: arguments.count
                )
            }
            return arguments.reduce(1, *)
        }

        registry.register(SemanticSymbols.gizmofy) { application, arguments, _ in
            guard arguments.count == 1, let argument = arguments.first else {
                throw SemanticArchitectureError.invalidArity(
                    symbol: application.symbol,
                    expected: .exact(1),
                    actual: arguments.count
                )
            }
            return try gizmofication(argument)
        }

        return registry
    }
}
