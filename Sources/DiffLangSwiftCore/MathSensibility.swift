import Foundation

public enum SemanticDiagnosticSeverity: String, Hashable, Codable, Sendable {
    case information
    case warning
    case error
}

public enum SemanticDiagnosticEvidence: String, Hashable, Codable, Sendable {
    case syntax
    case type
    case domain
    case units
    case equivalence
    case inferredIntent
}

/// A diagnostic with enough provenance for an editor to explain why it exists.
public struct SemanticDiagnostic: Hashable, Codable, Sendable {
    public var code: String
    public var severity: SemanticDiagnosticSeverity
    public var message: String
    public var evidence: SemanticDiagnosticEvidence
    public var path: SemanticNodePath
    public var span: SemanticSourceSpan?
    public var suggestedReplacement: String?

    public init(
        code: String,
        severity: SemanticDiagnosticSeverity,
        message: String,
        evidence: SemanticDiagnosticEvidence,
        path: SemanticNodePath = .root,
        span: SemanticSourceSpan? = nil,
        suggestedReplacement: String? = nil
    ) {
        self.code = code
        self.severity = severity
        self.message = message
        self.evidence = evidence
        self.path = path
        self.span = span
        self.suggestedReplacement = suggestedReplacement
    }
}

public enum SemanticCondition: Hashable, Codable, Sendable {
    case nonzero(SemanticNode)
    case nonnegative(SemanticNode)
    case positive(SemanticNode)
}

public enum SemanticObligationState: String, Hashable, Codable, Sendable {
    case proven
    case disproven
    case unresolved
}

/// A condition that must hold for an expression or claim to be valid.
public struct SemanticObligation: Hashable, Codable, Sendable {
    public var condition: SemanticCondition
    public var state: SemanticObligationState
    public var reason: String
    public var path: SemanticNodePath
    public var span: SemanticSourceSpan?

    public init(
        condition: SemanticCondition,
        state: SemanticObligationState,
        reason: String,
        path: SemanticNodePath,
        span: SemanticSourceSpan? = nil
    ) {
        self.condition = condition
        self.state = state
        self.reason = reason
        self.path = path
        self.span = span
    }
}

/// A normalized rational exponent used by dimensional analysis.
public struct DimensionalExponent: Hashable, Codable, Sendable {
    public var numerator: Int
    public var denominator: Int

    public init(_ numerator: Int, over denominator: Int = 1) {
        precondition(denominator != 0, "A dimensional exponent cannot divide by zero.")
        let sign = denominator < 0 ? -1 : 1
        let divisor = Self.greatestCommonDivisor(abs(numerator), abs(denominator))
        self.numerator = sign * numerator / divisor
        self.denominator = abs(denominator) / divisor
    }

    public static let zero = Self(0)
    public static let one = Self(1)

    fileprivate static func + (left: Self, right: Self) -> Self {
        Self(
            left.numerator * right.denominator + right.numerator * left.denominator,
            over: left.denominator * right.denominator
        )
    }

    fileprivate static prefix func - (value: Self) -> Self {
        Self(-value.numerator, over: value.denominator)
    }

    fileprivate static func * (left: Self, right: Self) -> Self {
        Self(
            left.numerator * right.numerator,
            over: left.denominator * right.denominator
        )
    }

    private static func greatestCommonDivisor(_ left: Int, _ right: Int) -> Int {
        var a = left
        var b = right
        while b != 0 {
            (a, b) = (b, a % b)
        }
        return max(1, a)
    }
}

extension DimensionalExponent: CustomStringConvertible {
    public var description: String {
        denominator == 1 ? String(numerator) : "\(numerator)/\(denominator)"
    }
}

/// A physical dimension independent of any particular unit spelling or scale.
/// For example, velocity is `L T^-1` whether written as m/s or km/h.
public struct PhysicalDimension: Hashable, Codable, Sendable {
    public var powers: [String: DimensionalExponent]

    public init(powers: [String: DimensionalExponent] = [:]) {
        self.powers = powers.filter { $0.value != .zero }
    }

    public static let dimensionless = Self()

    public static func base(_ symbol: String) -> Self {
        Self(powers: [symbol: .one])
    }

    public func multiplied(by other: Self) -> Self {
        combining(other, sign: .one)
    }

    public func divided(by other: Self) -> Self {
        combining(other, sign: DimensionalExponent(-1))
    }

    public func raised(to exponent: DimensionalExponent) -> Self {
        Self(powers: powers.mapValues { $0 * exponent })
    }

    private func combining(_ other: Self, sign: DimensionalExponent) -> Self {
        var result = powers
        for (name, exponent) in other.powers {
            result[name] = (result[name] ?? .zero) + exponent * sign
        }
        return Self(powers: result)
    }
}

extension PhysicalDimension: CustomStringConvertible {
    public var description: String {
        guard !powers.isEmpty else { return "dimensionless" }
        return powers.keys.sorted().compactMap { name in
            guard let exponent = powers[name] else { return nil }
            return exponent == .one ? name : "\(name)^\(exponent)"
        }.joined(separator: " ")
    }
}

public struct SemanticUnitEnvironment: Hashable, Codable, Sendable {
    public var variables: [String: PhysicalDimension]

    public init(variables: [String: PhysicalDimension] = [:]) {
        self.variables = variables
    }

    public subscript(_ name: String) -> PhysicalDimension? {
        get { variables[name] }
        set { variables[name] = newValue }
    }
}

public struct MathSensibilityReport: Hashable, Codable, Sendable {
    public var expression: SemanticNode
    public var inferredType: SemanticType?
    public var inferredDimension: PhysicalDimension?
    public var obligations: [SemanticObligation]
    public var diagnostics: [SemanticDiagnostic]

    public init(
        expression: SemanticNode,
        inferredType: SemanticType? = nil,
        inferredDimension: PhysicalDimension? = nil,
        obligations: [SemanticObligation] = [],
        diagnostics: [SemanticDiagnostic] = []
    ) {
        self.expression = expression
        self.inferredType = inferredType
        self.inferredDimension = inferredDimension
        self.obligations = obligations
        self.diagnostics = diagnostics
    }
}

/// Runs deterministic, independently testable semantic passes.
///
/// A future language-model intent pass can consume this report, but it does not
/// get to manufacture or override its mathematical evidence.
public struct MathSensibilityAnalyzer: Sendable {
    public var typeEnvironment: SemanticTypeEnvironment
    public var unitEnvironment: SemanticUnitEnvironment
    public var assumptions: Set<SemanticCondition>

    public init(
        typeEnvironment: SemanticTypeEnvironment = .init(),
        unitEnvironment: SemanticUnitEnvironment = .init(),
        assumptions: Set<SemanticCondition> = []
    ) {
        self.typeEnvironment = typeEnvironment
        self.unitEnvironment = unitEnvironment
        self.assumptions = assumptions
    }

    public func analyze(_ lowered: LoweredSemanticExpression) -> MathSensibilityReport {
        analyze(lowered.expression, sourceMap: lowered.sourceMap)
    }

    public func analyzeExpression(
        _ source: String,
        bridgeConfiguration: SemanticBridgeConfiguration = .init()
    ) throws -> MathSensibilityReport {
        let lowered = try DiffLangANTLRSemanticLowerer(
            bridgeConfiguration: bridgeConfiguration
        ).lowerExpression(source)
        return analyze(lowered)
    }

    public func analyze(
        _ expression: SemanticNode,
        sourceMap: SemanticSourceMap = .init()
    ) -> MathSensibilityReport {
        let checker = SemanticTypeChecker(environment: typeEnvironment)
        let inferredType = try? checker.type(of: expression)
        var typeDiagnostics = TypeDiagnosticCollector(
            checker: checker,
            sourceMap: sourceMap
        )
        var diagnostics = typeDiagnostics.collect(from: expression)

        var domain = DomainSensibilityCollector(
            assumptions: assumptions,
            sourceMap: sourceMap
        )
        domain.visit(expression, path: .root)
        diagnostics.append(contentsOf: domain.diagnostics)

        var units = DimensionalAnalysisCollector(
            environment: unitEnvironment,
            sourceMap: sourceMap
        )
        let inferredDimension = units.visit(expression, path: .root)
        diagnostics.append(contentsOf: units.diagnostics)
        diagnostics.sort {
            let left = $0.span?.utf16Location ?? Int.max
            let right = $1.span?.utf16Location ?? Int.max
            if left == right { return $0.code < $1.code }
            return left < right
        }

        return MathSensibilityReport(
            expression: expression,
            inferredType: inferredType,
            inferredDimension: inferredDimension,
            obligations: domain.obligations,
            diagnostics: diagnostics
        )
    }
}

private struct TypeDiagnosticCollector {
    let checker: SemanticTypeChecker
    let sourceMap: SemanticSourceMap
    private(set) var diagnostics: [SemanticDiagnostic] = []

    mutating func collect(from node: SemanticNode) -> [SemanticDiagnostic] {
        _ = visit(node, path: .root)
        return diagnostics
    }

    /// Returns false when a child already explains why the parent cannot type.
    private mutating func visit(_ node: SemanticNode, path: SemanticNodePath) -> Bool {
        var childrenSucceeded = true
        for (index, child) in semanticChildren(of: node).enumerated() {
            if !visit(child, path: path.appending(index)) {
                childrenSucceeded = false
            }
        }
        do {
            _ = try checker.type(of: node)
            return true
        } catch {
            if childrenSucceeded {
                diagnostics.append(
                    SemanticDiagnostic(
                        code: "semantic.type",
                        severity: .error,
                        message: (error as? LocalizedError)?.errorDescription
                            ?? String(describing: error),
                        evidence: .type,
                        path: path,
                        span: sourceMap.span(at: path)
                    )
                )
            }
            return false
        }
    }
}

private struct DomainSensibilityCollector {
    let assumptions: Set<SemanticCondition>
    let sourceMap: SemanticSourceMap
    private(set) var obligations: [SemanticObligation] = []
    private(set) var diagnostics: [SemanticDiagnostic] = []

    mutating func visit(_ node: SemanticNode, path: SemanticNodePath) {
        guard case .application(let symbol, let arguments) = node else { return }
        for (index, child) in arguments.enumerated() {
            visit(child, path: path.appending(index))
        }

        if [
            SemanticSymbols.arithmeticDivide,
            SemanticSymbols.arithmeticIntegerDivide,
            SemanticSymbols.arithmeticRemainder
        ].contains(symbol), arguments.count == 2 {
            require(
                .nonzero(arguments[1]),
                path: path.appending(1),
                reason: "A divisor must be nonzero.",
                unresolvedCode: "domain.nonzeroDivisor",
                disprovenCode: "domain.divisionByZero"
            )
        }

        if symbol == SemanticSymbols.arithmeticPower,
           arguments.count == 2,
           numericValue(of: arguments[1]).map({ $0 < 0 }) == true {
            require(
                .nonzero(arguments[0]),
                path: path.appending(0),
                reason: "A base raised to a negative power must be nonzero.",
                unresolvedCode: "domain.nonzeroNegativePowerBase",
                disprovenCode: "domain.zeroNegativePowerBase"
            )
        }

        if symbol == SemanticSymbols.elementarySquareRoot, arguments.count == 1 {
            require(
                .nonnegative(arguments[0]),
                path: path.appending(0),
                reason: "A real square root requires a nonnegative argument.",
                unresolvedCode: "domain.nonnegativeSquareRootArgument",
                disprovenCode: "domain.negativeSquareRootArgument"
            )
        }

        if symbol == SemanticSymbols.elementaryLogarithm, arguments.count == 1 {
            require(
                .positive(arguments[0]),
                path: path.appending(0),
                reason: "A real logarithm requires a positive argument.",
                unresolvedCode: "domain.positiveLogarithmArgument",
                disprovenCode: "domain.nonpositiveLogarithmArgument"
            )
        }

        if symbol == SemanticSymbols.relationEqual, arguments.count == 2 {
            checkSquareRootIdentity(arguments[0], arguments[1], path: path)
            checkSquareRootIdentity(arguments[1], arguments[0], path: path)
        }
    }

    private mutating func checkSquareRootIdentity(
        _ possibleRoot: SemanticNode,
        _ claimedValue: SemanticNode,
        path: SemanticNodePath
    ) {
        guard case .application(let rootSymbol, let rootArguments) = possibleRoot,
              rootSymbol == SemanticSymbols.elementarySquareRoot,
              rootArguments.count == 1,
              case .application(let powerSymbol, let powerArguments) = rootArguments[0],
              powerSymbol == SemanticSymbols.arithmeticPower,
              powerArguments.count == 2,
              numericValue(of: powerArguments[1]) == 2,
              powerArguments[0] == claimedValue else { return }

        require(
            .nonnegative(claimedValue),
            path: path,
            reason: "sqrt(x^2) equals |x| over the reals; equality with x requires x ≥ 0.",
            unresolvedCode: "equivalence.squareRootOfSquare",
            disprovenCode: "equivalence.falseSquareRootOfSquare",
            evidence: .equivalence
        )
    }

    private mutating func require(
        _ condition: SemanticCondition,
        path: SemanticNodePath,
        reason: String,
        unresolvedCode: String,
        disprovenCode: String,
        evidence: SemanticDiagnosticEvidence = .domain
    ) {
        let state = prove(condition)
        let sourceSpan = sourceMap.span(at: path)
        obligations.append(
            SemanticObligation(
                condition: condition,
                state: state,
                reason: reason,
                path: path,
                span: sourceSpan
            )
        )
        guard state != .proven else { return }
        diagnostics.append(
            SemanticDiagnostic(
                code: state == .disproven ? disprovenCode : unresolvedCode,
                severity: state == .disproven ? .error : .warning,
                message: reason,
                evidence: evidence,
                path: path,
                span: sourceSpan
            )
        )
    }

    private func prove(_ condition: SemanticCondition) -> SemanticObligationState {
        if assumptions.contains(condition) { return .proven }
        switch condition {
        case .nonzero(let expression):
            if assumptions.contains(.positive(expression)) { return .proven }
            guard let value = numericValue(of: expression) else { return .unresolved }
            return value == 0 ? .disproven : .proven

        case .nonnegative(let expression):
            if assumptions.contains(.positive(expression)) { return .proven }
            if isEvenPower(expression) { return .proven }
            guard let value = numericValue(of: expression) else { return .unresolved }
            return value >= 0 ? .proven : .disproven

        case .positive(let expression):
            guard let value = numericValue(of: expression) else { return .unresolved }
            return value > 0 ? .proven : .disproven
        }
    }

    private func isEvenPower(_ node: SemanticNode) -> Bool {
        guard case .application(let symbol, let arguments) = node,
              symbol == SemanticSymbols.arithmeticPower,
              arguments.count == 2,
              let exponent = integerValue(of: arguments[1]) else { return false }
        return exponent.isMultiple(of: 2)
    }
}

private struct DimensionalAnalysisCollector {
    let environment: SemanticUnitEnvironment
    let sourceMap: SemanticSourceMap
    private(set) var diagnostics: [SemanticDiagnostic] = []

    mutating func visit(
        _ node: SemanticNode,
        path: SemanticNodePath
    ) -> PhysicalDimension? {
        switch node {
        case .literal:
            return .dimensionless
        case .variable(let variable):
            return environment[variable.name]
        case .attributed(let value, _):
            return visit(value, path: path)
        case .application(let symbol, let arguments):
            let dimensions = arguments.enumerated().map {
                visit($0.element, path: path.appending($0.offset))
            }
            return dimension(
                of: symbol,
                arguments: arguments,
                dimensions: dimensions,
                path: path
            )
        case .symbol, .binding, .opaque:
            return nil
        }
    }

    private mutating func dimension(
        of symbol: SymbolID,
        arguments: [SemanticNode],
        dimensions: [PhysicalDimension?],
        path: SemanticNodePath
    ) -> PhysicalDimension? {
        if [SemanticSymbols.arithmeticAdd, SemanticSymbols.arithmeticSubtract]
            .contains(symbol) {
            return requireMatching(dimensions, symbol: symbol, path: path)
        }
        if symbol == SemanticSymbols.arithmeticMultiply,
           let left = dimension(at: 0, in: dimensions),
           let right = dimension(at: 1, in: dimensions) {
            return left.multiplied(by: right)
        }
        if [
            SemanticSymbols.arithmeticDivide,
            SemanticSymbols.arithmeticIntegerDivide
        ].contains(symbol),
           let left = dimension(at: 0, in: dimensions),
           let right = dimension(at: 1, in: dimensions) {
            return left.divided(by: right)
        }
        if symbol == SemanticSymbols.arithmeticRemainder {
            return requireMatching(dimensions, symbol: symbol, path: path)
        }
        if symbol == SemanticSymbols.arithmeticPower,
           let base = dimension(at: 0, in: dimensions),
           arguments.count == 2,
           let exponent = integerValue(of: arguments[1]) {
            return base.raised(to: DimensionalExponent(exponent))
        }
        if symbol == SemanticSymbols.elementarySquareRoot,
           let argument = dimension(at: 0, in: dimensions) {
            return argument.raised(to: DimensionalExponent(1, over: 2))
        }
        if symbol == SemanticSymbols.elementaryAbsoluteValue {
            return dimension(at: 0, in: dimensions)
        }
        if symbol == SemanticSymbols.elementaryLogarithm,
           let argument = dimension(at: 0, in: dimensions) {
            if argument != .dimensionless {
                appendMismatch(
                    code: "units.logarithmRequiresDimensionlessArgument",
                    message: "A logarithm requires a dimensionless argument, not \(argument).",
                    path: path.appending(0)
                )
            }
            return .dimensionless
        }
        if [
            SemanticSymbols.relationEqual,
            SemanticSymbols.relationNotEqual,
            SemanticSymbols.relationLess,
            SemanticSymbols.relationLessEqual,
            SemanticSymbols.relationGreater,
            SemanticSymbols.relationGreaterEqual
        ].contains(symbol) {
            _ = requireMatching(dimensions, symbol: symbol, path: path)
            return .dimensionless
        }
        return nil
    }

    private func dimension(
        at index: Int,
        in dimensions: [PhysicalDimension?]
    ) -> PhysicalDimension? {
        guard dimensions.indices.contains(index) else { return nil }
        return dimensions[index]
    }

    private mutating func requireMatching(
        _ dimensions: [PhysicalDimension?],
        symbol: SymbolID,
        path: SemanticNodePath
    ) -> PhysicalDimension? {
        let known = dimensions.compactMap { $0 }
        guard let first = known.first else { return nil }
        guard known.dropFirst().allSatisfy({ $0 == first }) else {
            let rendered = known.map(\.description).joined(separator: " and ")
            appendMismatch(
                code: "units.incompatibleDimensions",
                message: "\(symbol) cannot combine \(rendered).",
                path: path
            )
            return nil
        }
        return first
    }

    private mutating func appendMismatch(
        code: String,
        message: String,
        path: SemanticNodePath
    ) {
        diagnostics.append(
            SemanticDiagnostic(
                code: code,
                severity: .error,
                message: message,
                evidence: .units,
                path: path,
                span: sourceMap.span(at: path)
            )
        )
    }
}

private func semanticChildren(of node: SemanticNode) -> [SemanticNode] {
    switch node {
    case .application(_, let arguments): arguments
    case .binding(_, _, let body): [body]
    case .attributed(let value, _): [value]
    case .literal, .variable, .symbol, .opaque: []
    }
}

private func numericValue(of node: SemanticNode) -> Double? {
    switch node {
    case .literal(.integer(let text)):
        return Double(text)
    case .literal(.real(let value)):
        return value
    case .application(let symbol, let arguments)
        where symbol == SemanticSymbols.arithmeticNegate && arguments.count == 1:
        return numericValue(of: arguments[0]).map(-)
    case .application(let symbol, let arguments)
        where symbol == SemanticSymbols.elementaryAbsoluteValue && arguments.count == 1:
        return numericValue(of: arguments[0]).map(abs)
    default:
        return nil
    }
}

private func integerValue(of node: SemanticNode) -> Int? {
    guard case .literal(.integer(let text)) = node else { return nil }
    return Int(text)
}

private extension Array {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
