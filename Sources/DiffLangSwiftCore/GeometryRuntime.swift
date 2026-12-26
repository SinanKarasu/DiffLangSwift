import Foundation

public struct GeometryManifold: Hashable, Codable, Sendable {
    public let name: String
    public let dimension: Int
    public let isEuclidean: Bool
    /// Set when this manifold is an open subset of another one.
    public let region: GeometryRegion?

    public init(name: String, dimension: Int, isEuclidean: Bool, region: GeometryRegion? = nil) {
        self.name = name
        self.dimension = dimension
        self.isEuclidean = isEuclidean
        self.region = region
    }
}

public struct GeometryPoint: Hashable, Codable, Sendable {
    public let manifold: String
    public let chart: String
    public let coordinates: [Double]
}

public struct GeometryVector: Hashable, Codable, Sendable {
    public let basePoint: GeometryPoint
    public let components: [Double]
}

public struct GeometryMap: Hashable, Codable, Sendable {
    public let name: String
    public let parameters: [GeometryParameter]
    public let codomain: String
    public let chart: ManifoldChart?
    public let body: SemanticNode
    public let sourceMap: SemanticSourceMap
    /// Value snapshots implement ordinary lexical capture, not reactive bindings.
    public let captures: [String: GeometryValue]
    /// Set for a family of maps: the parameter lists still to come after `parameters`.
    public let laterParameters: [[GeometryParameter]]?

    init(name: String, parameters: [GeometryParameter], codomain: String, chart: ManifoldChart?, body: SemanticNode,
         sourceMap: SemanticSourceMap, captures: [String: GeometryValue], laterParameters: [[GeometryParameter]]? = nil) {
        self.name = name
        self.parameters = parameters
        self.codomain = codomain
        self.chart = chart
        self.body = body
        self.sourceMap = sourceMap
        self.captures = captures
        self.laterParameters = laterParameters
    }

    public var isFamily: Bool { laterParameters?.isEmpty == false }

    /// What a family returns once `parameters` are given. Nil for an ordinary map.
    func member(name: String? = nil, body: SemanticNode? = nil, captures: [String: GeometryValue]? = nil) -> GeometryMap? {
        guard let later = laterParameters, let next = later.first else { return nil }
        return GeometryMap(name: name ?? self.name, parameters: next, codomain: codomain, chart: nil, body: body ?? self.body,
                           sourceMap: sourceMap, captures: captures ?? self.captures,
                           laterParameters: later.count > 1 ? Array(later.dropFirst()) : nil)
    }
}

public struct GeometryPlot: Hashable, Codable, Sendable {
    public let map: String
    public let parameters: [Double]
    public let points: [GeometryPoint]
    public let backend: String
}

/// The derivative of a map of one real parameter, as a coordinate matrix.
/// `method` says whether it is exact or a numerical estimate.
public struct GeometryDifferential: Hashable, Codable, Sendable {
    public let map: String
    public let parameter: Double
    public let target: GeometryPoint?
    public let matrix: [[Double]]
    public let method: String
    /// Zero when the derivative is symbolic.
    public let step: Double
}

public indirect enum GeometryValue: Hashable, Codable, Sendable {
    case real(Double)
    case boolean(Bool)
    case array([GeometryValue])
    case manifold(GeometryManifold)
    case chart(ManifoldChart)
    case point(GeometryPoint)
    case vector(GeometryVector)
    case map(GeometryMap)
    case plot(GeometryPlot)
    case differential(GeometryDifferential)
    case transition(GeometryTransition)
    case interval(GeometryInterval)
}

public struct GeometryExecutionResult: Hashable, Codable, Sendable {
    public let formatVersion: Int
    public let bindings: [String: GeometryValue]
    public let displays: [GeometryValue]

    public init(formatVersion: Int = 2, bindings: [String: GeometryValue], displays: [GeometryValue]) {
        self.formatVersion = formatVersion
        self.bindings = bindings
        self.displays = displays
    }

    public var textualOutput: String {
        let declarations = bindings.keys.sorted().map { "\($0) = \(bindings[$0]!.summary)" }
        return (declarations + displays.map(\.summary)).joined(separator: "\n")
    }
}

public extension GeometryValue {
    var summary: String {
        switch self {
        case .real(let value): return String(value)
        case .boolean(let value): return String(value)
        case .array(let values): return "[" + values.map(\.summary).joined(separator: ", ") + "]"
        case .manifold(let m):
            let region = m.region.map { ", open subset of \($0.parent)" } ?? ""
            return "Manifold \(m.name), dimension \(m.dimension)\(region)"
        case .chart(let c): return "Chart \(c.name) on \(c.manifold) (\(c.coordinates.map(\.name).joined(separator: ", ")))"
        case .point(let p): return "Point on \(p.manifold) in \(p.chart): \(p.coordinates)"
        case .vector(let v): return "Tangent vector at \(GeometryValue.point(v.basePoint).summary): \(v.components)"
        case .map(let map) where map.isFamily:
            let lists = ([map.parameters] + (map.laterParameters ?? [])).map { "(\($0.map(\.name).joined(separator: ", ")))" }
            return "Family of maps \(map.name)\(lists.joined()) → \(map.codomain)"
        case .map(let map):
            let formula = map.body.formulaText.map { ": \(map.parameters.map(\.name).joined(separator: ", ")) ↦ \($0)" } ?? ""
            return "Map \(map.name) → \(map.codomain)\(formula)"
        case .plot(let plot): return "Plot \(plot.map): \(plot.points.count) samples (\(plot.backend))"
        case .differential(let d): return "d\(d.map) at \(d.parameter): \(d.matrix) (\(d.method)\(d.step == 0 ? "" : ", step=\(d.step)"))"
        case .transition(let t):
            return "Transition \(t.source.name) → \(t.target.name)\(t.inverse == nil ? "" : ", inverse") checked at \(t.checkedPoints) points"
        case .interval(let interval): return "Interval (\(interval.lower), \(interval.upper))"
        }
    }
}

private extension SemanticNode {
    /// Leaves are replaced in place, so paths in the source map stay valid.
    func substituting(_ values: [String: SemanticNode]) -> SemanticNode {
        switch self {
        case .variable(let variable): return values[variable.name] ?? self
        case .application(let symbol, let arguments):
            return .application(operator: symbol, arguments: arguments.map { $0.substituting(values) })
        case .attributed(let value, let attributes):
            return .attributed(value.substituting(values), attributes: attributes.map {
                SemanticAttribute(key: $0.key, value: $0.value.substituting(values))
            })
        case .literal, .symbol, .binding, .opaque: return self
        }
    }
}

/// Small extension seam for pure local operations. Transport/session adapters
/// can instead consume GeometryProgram directly without adding parser rules.
public protocol GeometryNativeOperation: Sendable {
    var name: String { get }
    func evaluate(positional: [GeometryValue], named: [String: GeometryValue]) throws -> GeometryValue
}

public struct GeometryReferenceRuntime: Sendable {
    private let operations: [String: any GeometryNativeOperation]
    private let symbolics: (any GeometrySymbolics)?
    private let arithmetic: any GeometryArithmetic

    /// With `symbolics`, derivatives are exact. Without it, curve derivatives are
    /// central differences, and operations that need a formula are unavailable.
    /// `arithmetic` decides how numbers are computed.
    public init(operations: [any GeometryNativeOperation] = [], symbolics: (any GeometrySymbolics)? = nil,
                arithmetic: any GeometryArithmetic = Binary64Arithmetic()) throws {
        var registry: [String: any GeometryNativeOperation] = [:]
        for operation in operations {
            guard !GeometryEvaluator.builtins.contains(operation.name),
                  registry.updateValue(operation, forKey: operation.name) == nil else {
                throw GeometricDialectError("Duplicate operation '\(operation.name)'.", source: .unknown)
            }
        }
        self.operations = registry
        self.symbolics = symbolics
        self.arithmetic = arithmetic
    }

    public func run(_ program: GeometryProgram) throws -> GeometryExecutionResult {
        guard program.formatVersion == GeometryProgram.currentFormatVersion else {
            throw GeometricDialectError("Unsupported geometry IR version.", source: .unknown)
        }
        var values: [String: GeometryValue] = [:]
        var mutable: Set<String> = []
        var displays: [GeometryValue] = []
        var evaluator = GeometryEvaluator(operations: operations, symbolics: symbolics, arithmetic: arithmetic)
        for statement in program.statements {
            try Task.checkCancellation()
            let location = statement.source
            func available(_ name: String) throws {
                guard values[name] == nil, !GeometryEvaluator.builtins.contains(name),
                      operations[name] == nil, !["Real", "Bool", "pi", "π"].contains(name) else {
                    throw GeometricDialectError("The name '\(name)' is already declared or reserved.", source: location)
                }
            }
            var declared: String?
            defer { if let declared, let value = values[declared] { evaluator.atlas.insert(value) } }
            switch statement.form {
            case .openSubset(let name, let chartName, let condition):
                try available(name)
                guard case .chart(let chart) = values[chartName], let parent = evaluator.atlas.manifold(chart.manifold) else {
                    throw GeometricDialectError("Unknown chart '\(chartName)'.", source: location)
                }
                values[name] = .manifold(GeometryManifold(name: name, dimension: parent.dimension, isEuclidean: false,
                    region: GeometryRegion(parent: parent.name, condition: try evaluator.chartFunction(
                        name, on: chart, codomain: "Bool", body: condition, sourceMap: statement.sourceMap, values: values))))
                declared = name
            case .transition(let sourceName, let targetName, let maps):
                func chart(_ name: String) throws -> ManifoldChart {
                    guard case .chart(let chart) = values[name] else {
                        throw GeometricDialectError("Unknown chart '\(name)'.", source: location)
                    }
                    return chart
                }
                let name = "\(sourceName) → \(targetName)"
                values[name] = .transition(try evaluator.transition(from: chart(sourceName), to: chart(targetName),
                    maps: maps, sourceMap: statement.sourceMap, values: values, location: location))
                declared = name
            case .manifold(let name, let dimension):
                try available(name)
                guard dimension > 0 else { throw GeometricDialectError("Manifold dimension must be positive.", source: location) }
                values[name] = .manifold(GeometryManifold(name: name, dimension: dimension, isEuclidean: false))
                declared = name
            case .chart(let chart):
                try available(chart.name)
                guard let m = evaluator.manifold(chart.manifold, in: values) else {
                    throw GeometricDialectError("Unknown manifold '\(chart.manifold)'.", source: location)
                }
                guard chart.coordinates.count == m.dimension,
                      Set(chart.coordinates.map(\.name)).count == chart.coordinates.count else {
                    throw GeometricDialectError("Chart coordinates must be distinct and match the manifold dimension.", source: location)
                }
                // Resolve aliases to the original manifold identity.
                values[chart.name] = .chart(ManifoldChart(name: chart.name, manifold: m.name,
                    coordinates: chart.coordinates, source: location))
                declared = chart.name
            case .binding(let name, let isMutable, let expression):
                try available(name)
                let value = try evaluator.evaluate(expression, sourceMap: statement.sourceMap, values: values)
                if case .manifold(let m) = value {
                    // Manifold declarations create identity; aliasing one never
                    // silently invents a new manifold with identical coordinates.
                    values[name] = m.name.isEmpty
                        ? .manifold(GeometryManifold(name: name, dimension: m.dimension, isEuclidean: m.isEuclidean))
                        : value
                    declared = name
                    guard !isMutable else {
                        throw GeometricDialectError("Manifold identities must use let.", source: location)
                    }
                } else {
                    values[name] = value
                }
                if isMutable { mutable.insert(name) }
            case .assignment(let name, let expression):
                guard mutable.contains(name), let old = values[name] else {
                    throw GeometricDialectError("'\(name)' is not a mutable binding.", source: location)
                }
                let value = try evaluator.evaluate(expression, sourceMap: statement.sourceMap, values: values)
                guard evaluator.sameType(old, value) else {
                    throw GeometricDialectError("Assignment changes the type or geometric domain of '\(name)'.", source: location)
                }
                values[name] = value
            case .map(let name, let parameters, let codomain, let chartName, let body, let laterParameters):
                try available(name)
                let chart: ManifoldChart?
                let actualParameters: [GeometryParameter]
                if let chartName {
                    guard case .chart(let c) = values[chartName] else {
                        throw GeometricDialectError("Unknown chart '\(chartName)'.", source: location)
                    }
                    chart = c
                    actualParameters = c.coordinates.map { GeometryParameter(name: $0.name, domain: "Real") }
                } else {
                    chart = nil
                    actualParameters = parameters
                }
                let allParameters = actualParameters + (laterParameters ?? []).flatMap(\.self)
                let domains = allParameters.map(\.domain) + [codomain]
                let scope = Set(allParameters.map(\.name))
                guard scope.count == allParameters.count else {
                    throw GeometricDialectError("Repeated map parameter.", source: location)
                }
                // Such a name would hide the domain once the family has its parameters.
                if let laterParameters, !laterParameters.isEmpty, let hidden = domains.first(where: scope.contains) {
                    throw GeometricDialectError("The parameter '\(hidden)' is named like a domain of this family.", source: location)
                }
                for type in domains {
                    guard type == "Real" || type == "Bool" || evaluator.manifold(type, in: values) != nil
                        || evaluator.isReal(type, values: values) else {
                        throw GeometricDialectError("Unknown map domain/codomain '\(type)'.", source: location)
                    }
                }
                try evaluator.validate(body, sourceMap: statement.sourceMap, names: Set(values.keys).union(scope))
                values[name] = .map(GeometryMap(name: name, parameters: actualParameters,
                    codomain: codomain, chart: chart, body: body,
                    sourceMap: statement.sourceMap, captures: values, laterParameters: laterParameters))
            case .expression(let expression):
                displays.append(try evaluator.evaluate(expression, sourceMap: statement.sourceMap, values: values))
            }
        }
        return GeometryExecutionResult(bindings: values, displays: displays)
    }
}

struct GeometryEvaluator {
    let operations: [String: any GeometryNativeOperation]
    let symbolics: (any GeometrySymbolics)?
    let arithmetic: any GeometryArithmetic
    var atlas = GeometryAtlas()
    var lowering: CoordinateLowering { CoordinateLowering(atlas: atlas, arithmetic: arithmetic) }
    static let builtins = GeometryBuiltins.names

    func fail(_ message: String, _ source: SourceLocation) -> GeometricDialectError {
        GeometricDialectError(message, source: source)
    }

    func manifold(_ name: String, in values: [String: GeometryValue]) -> GeometryManifold? {
        guard case .manifold(let m) = values[name] else { return nil }; return m
    }

    func sameType(_ lhs: GeometryValue, _ rhs: GeometryValue) -> Bool {
        switch (lhs, rhs) {
        case (.real, .real), (.boolean, .boolean): return true
        case (.point(let a), .point(let b)): return a.manifold == b.manifold
        case (.vector(let a), .vector(let b)): return a.basePoint == b.basePoint
        case (.array(let a), .array(let b)):
            return a.count == b.count && zip(a,b).allSatisfy { sameType($0, $1) }
        default: return lhs == rhs
        }
    }

    func validate(_ node: SemanticNode, sourceMap: SemanticSourceMap,
                  path: SemanticNodePath = .root, names: Set<String>) throws {
        switch node {
        case .variable(let variable):
            let name = variable.name
            guard names.contains(name) || Self.builtins.contains(name) || operations[name] != nil
                || GeometryBuiltins.constant(named: name) != nil else {
                throw fail("Unknown name '\(name)' in map body.",
                           sourceMap.nearestSpan(at: path)?.start ?? .unknown)
            }
        case .application(_, let arguments):
            for (index, argument) in arguments.enumerated() {
                try validate(argument, sourceMap: sourceMap, path: path.appending(index), names: names)
            }
        case .attributed(let value, let attributes):
            try validate(value, sourceMap: sourceMap, path: path.appending(0), names: names)
            for (index, attribute) in attributes.enumerated() {
                try validate(attribute.value, sourceMap: sourceMap,
                             path: path.appending(index + 1), names: names)
            }
        case .literal, .symbol, .binding, .opaque: break
        }
    }

    func evaluate(_ node: SemanticNode, sourceMap: SemanticSourceMap, path: SemanticNodePath = .root,
                  values: [String: GeometryValue], named: [String: GeometryValue] = [:],
                  depth: Int = 0) throws -> GeometryValue {
        try Task.checkCancellation()
        // Computed on demand: literals and names only need it when they fail.
        var location: SourceLocation { sourceMap.nearestSpan(at: path)?.start ?? .unknown }
        guard depth < 128 else { throw fail("Map evaluation depth exceeded.", location) }
        func eval(_ child: SemanticNode, at component: Int) throws -> GeometryValue {
            try evaluate(child, sourceMap: sourceMap, path: path.appending(component),
                         values: values, depth: depth + 1)
        }
        switch node {
        case .literal(.integer), .literal(.real), .attributed(.literal(.integer), _), .attributed(.literal(.real), _):
            guard let number = arithmetic.value(ofLiteral: node) else {
                throw fail("Literal exceeds reference binary64 range.", location)
            }
            return number
        case .literal(.boolean(let flag)): return .boolean(flag)
        case .variable(let variable):
            if let value = values[variable.name] { return value }
            if let constant = arithmetic.constant(named: variable.name) { return constant }
            throw fail("Unknown value '\(variable.name)'.", location)
        case .attributed(let value, let attributes):
            var arguments: [String: GeometryValue] = [:]
            for (index, attribute) in attributes.enumerated()
            where attribute.key == SemanticSymbols.namedArgument(attribute.key.name) {
                arguments[attribute.key.name] = try eval(attribute.value, at: index + 1)
            }
            return try evaluate(value, sourceMap: sourceMap, path: path.appending(0),
                                values: values, named: arguments, depth: depth + 1)
        case .application(let symbol, let arguments):
            return try apply(symbol, arguments, named: named, values: values,
                             source: location, depth: depth, eval: eval)
        case .literal(.string), .symbol, .binding, .opaque:
            throw fail("Unsupported geometry expression.", location)
        }
    }

    /// Real numbers, or an interval of them.
    func isReal(_ domain: String, values: [String: GeometryValue]) -> Bool {
        if case .interval = values[domain] { return true }
        return domain == "Real"
    }

    private func apply(_ symbol: SymbolID, _ arguments: [SemanticNode], named: [String: GeometryValue],
                       values: [String: GeometryValue], source: SourceLocation, depth: Int,
                       eval: (SemanticNode, Int) throws -> GeometryValue) throws -> GeometryValue {
        func all() throws -> [GeometryValue] {
            try arguments.enumerated().map { try eval($0.element, $0.offset) }
        }
        func requireCount(_ count: Int) throws {
            guard arguments.count == count, named.isEmpty else {
                throw fail("'\(symbol)' expects \(count) positional operands.", source)
            }
        }
        switch symbol {
        case SemanticSymbols.list:
            guard named.isEmpty else { throw fail("Arrays do not accept named elements.", source) }
            return .array(try all())
        case SemanticSymbols.collectionIndex:
            try requireCount(2)
            guard case .array(let array) = try eval(arguments[0], 0),
                  case .real(let i) = try eval(arguments[1], 1),
                  i >= 0, i < Double(array.count), i.rounded() == i else {
                throw fail("Index requires an array and an in-range zero-based integer.", source)
            }
            return array[Int(i)]
        case SemanticSymbols.logicNot:
            try requireCount(1)
            guard case .boolean(let flag) = try eval(arguments[0], 0) else {
                throw fail("Unary '!' has an incompatible operand.", source)
            }
            return .boolean(!flag)
        case SemanticSymbols.arithmeticNegate, SemanticSymbols.arithmeticPositive:
            try requireCount(1)
            let negates = symbol == SemanticSymbols.arithmeticNegate
            guard let value = try number(symbol, [eval(arguments[0], 0)], source) else {
                throw fail("Unary '\(negates ? "-" : "+")' has an incompatible operand.", source)
            }
            return value
        case SemanticSymbols.geometryApply:
            guard let callee = arguments.first else { throw fail("Call has no callee.", source) }
            let positional = try arguments.dropFirst().enumerated().map { try eval($0.element, $0.offset + 1) }
            if case .variable(let name) = callee, values[name.name] == nil {
                guard let operation = operations[name.name] else {
                    throw fail("Unsupported operation '\(name.name)'.", source)
                }
                return try operation.evaluate(positional: positional, named: named)
            }
            guard case .map(let map) = try eval(callee, 0) else { throw fail("Value is not a map.", source) }
            guard named.isEmpty else { throw fail("User maps currently take positional arguments.", source) }
            return try invoke(map, positional, source: source, depth: depth + 1)
        default: break
        }
        if let name = GeometryBuiltins.name(of: symbol) {
            guard values[name] == nil else { throw fail("Value is not a map.", source) }
            return try builtin(name, all(), named: named, values: values, source: source, depth: depth)
        }
        guard let operation = Self.binaryOperators[symbol] else {
            throw fail("Unsupported operation '\(symbol)'.", source)
        }
        try requireCount(2)
        let a = try eval(arguments[0], 0)
        if operation == "&&", case .boolean(false) = a { return .boolean(false) }
        if operation == "||", case .boolean(true) = a { return .boolean(true) }
        let b = try eval(arguments[1], 1)
        if let value = try number(symbol, [a, b], source) { return value }
        return try binary(operation, a, b, values: values, source: source)
    }

    static let binaryOperators: [SymbolID: String] = [
        SemanticSymbols.arithmeticAdd: "+", SemanticSymbols.arithmeticSubtract: "-",
        SemanticSymbols.arithmeticMultiply: "*", SemanticSymbols.arithmeticDivide: "/",
        SemanticSymbols.arithmeticPower: "^", SemanticSymbols.relationLess: "<",
        SemanticSymbols.relationLessEqual: "<=", SemanticSymbols.relationGreater: ">",
        SemanticSymbols.relationGreaterEqual: ">=", SemanticSymbols.relationEqual: "==",
        SemanticSymbols.relationNotEqual: "!=", SemanticSymbols.logicAnd: "&&",
        SemanticSymbols.logicOr: "||"
    ]

    /// Nil when `symbol` and `operands` are not a computation with numbers.
    func number(_ symbol: SymbolID, _ operands: [GeometryValue], _ source: SourceLocation) throws -> GeometryValue? {
        do { return try arithmetic.apply(symbol, to: operands) } catch let error as GeometryArithmeticError {
            throw fail(error.message, source)
        }
    }

    func scalar(_ value: GeometryValue, _ location: SourceLocation) throws -> Double {
        guard case .real(let number) = value, number.isFinite else { throw fail("Expected a finite real scalar.", location) }
        return number
    }

    func numbers(_ value: GeometryValue, _ location: SourceLocation) throws -> [Double] {
        guard case .array(let entries) = value else { throw fail("Expected a coordinate/component array.", location) }
        return try entries.map { try scalar($0, location) }
    }

    func inRange(_ numbers: [Double], chart: ManifoldChart, source: SourceLocation) throws {
        guard numbers.count == chart.coordinates.count else { throw fail("Coordinate count does not match chart '\(chart.name)'.", source) }
        for (n,c) in zip(numbers, chart.coordinates) {
            guard n.isFinite, n > (c.lowerBound ?? -.infinity), n < (c.upperBound ?? .infinity) else {
                throw fail("Coordinate '\(c.name)' lies outside its open range.", source)
            }
        }
    }

    func invoke(_ map: GeometryMap, _ args: [GeometryValue], source: SourceLocation, depth: Int) throws -> GeometryValue {
        guard depth < 128 else { throw fail("Map evaluation depth exceeded.", source) }
        var local = map.captures
        var actual = args
        if let chart = map.chart {
            if args.count == 1, case .point(let point) = args[0] {
                actual = try convert(point, to: chart, source: source, depth: depth + 1).coordinates.map(GeometryValue.real)
            }
            try inRange(try actual.map { try scalar($0, source) }, chart: chart, source: source)
        }
        guard actual.count == map.parameters.count else { throw fail("Map '\(map.name)' argument count mismatch.", source) }
        for (p,arg) in zip(map.parameters, actual) {
            guard try accepts(arg, domain: p.domain, values: map.captures, source: source, depth: depth) else { throw fail("Map parameter '\(p.name)' expects \(p.domain).", source) }
            local[p.name] = arg
        }
        // A family returns the map of its next parameters. Numbers are written into the
        // body, so that the formula shown for the member is its own.
        if map.isFamily {
            var given: [String: SemanticNode] = [:]
            for (parameter, argument) in zip(map.parameters, actual) { given[parameter.name] = arithmetic.formula(of: argument) }
            let shown = map.parameters.map { given[$0.name]?.formulaText ?? $0.name }.joined(separator: ", ")
            if let member = map.member(name: "\(map.name)(\(shown))", body: map.body.substituting(given), captures: local) {
                return .map(member)
            }
        }
        let result = try evaluate(map.body, sourceMap: map.sourceMap, values: local, depth: depth + 1)
        guard try accepts(result, domain: map.codomain, values: map.captures, source: source, depth: depth) else {
            throw fail("Map '\(map.name)' result does not belong to \(map.codomain).", map.sourceMap.span(at: .root)?.start ?? source)
        }
        return result
    }

    func accepts(_ value: GeometryValue, domain: String, values: [String: GeometryValue],
                 source: SourceLocation, depth: Int) throws -> Bool {
        switch value {
        case .real(let number):
            if case .interval(let interval) = values[domain] { return number > interval.lower && number < interval.upper }
            return domain == "Real"
        case .boolean: return domain == "Bool"
        case .point(let point):
            guard let manifold = manifold(domain, in: values) else { return false }
            return try contains(point, in: manifold.name, source: source, depth: depth + 1)
        default: return false
        }
    }

    func binary(_ operation: String, _ a: GeometryValue, _ b: GeometryValue,
                values: [String: GeometryValue], source: SourceLocation) throws -> GeometryValue {
        if case .boolean(let x) = a, case .boolean(let y) = b {
            switch operation {
            case "&&": return .boolean(x && y)
            case "||": return .boolean(x || y)
            case "==": return .boolean(x == y)
            case "!=": return .boolean(x != y)
            default: break
            }
        }
        if case .vector(let v) = a, case .real(let scale) = b, operation == "*" {
            let components = v.components.map { $0 * scale }
            guard components.allSatisfy(\.isFinite) else { throw fail("Vector scaling overflow.", source) }
            return .vector(GeometryVector(basePoint: v.basePoint, components: components))
        }
        if case .real = a, case .vector = b, operation == "*" {
            return try binary(operation, b, a, values: values, source: source)
        }
        if case .vector(let x) = a, case .vector(let y) = b,
           x.basePoint == y.basePoint, x.components.count == y.components.count,
           operation == "+" || operation == "-" {
            let components = zip(x.components,y.components).map { operation == "+" ? $0+$1 : $0-$1 }
            guard components.allSatisfy(\.isFinite) else { throw fail("Vector arithmetic overflow.", source) }
            return .vector(GeometryVector(basePoint: x.basePoint, components: components))
        }
        // Affine operations require an explicit Euclidean ambient space and its
        // canonical chart; arbitrary manifold points cannot be subtracted.
        if case .point(let p) = a, p.chart == atlas.canonicalChart(containing: p.manifold)?.name {
            if operation == "-", case .point(let q) = b,
               p.manifold == q.manifold, p.chart == q.chart {
                let components = zip(p.coordinates,q.coordinates).map(-)
                guard components.allSatisfy(\.isFinite) else { throw fail("Point displacement overflow.", source) }
                return .vector(GeometryVector(basePoint: q, components: components))
            }
            if operation == "+", case .vector(let v) = b, v.basePoint == p {
                let coordinates = zip(p.coordinates,v.components).map(+)
                guard coordinates.allSatisfy(\.isFinite) else { throw fail("Point translation overflow.", source) }
                return .point(GeometryPoint(manifold: p.manifold, chart: p.chart, coordinates: coordinates))
            }
        }
        throw fail("Incompatible operands, fibers, or coordinate representations for '\(operation)'.", source)
    }

    func builtin(_ name: String, _ args: [GeometryValue], named: [String: GeometryValue],
                 values: [String: GeometryValue], source: SourceLocation, depth: Int) throws -> GeometryValue {
        for case .map(let map) in args where map.isFamily {
            throw fail("'\(map.name)' is a family of maps. Give its parameters first, as in \(name)(\(map.name)(...)).", source)
        }
        if name == "plot" { return try plot(args, named: named, source: source, depth: depth) }
        if ["differential", "jacobian", "velocity", "acceleration", "unitTangent", "speed", "curvature", "torsion"].contains(name) {
            if args.count == 1, named.isEmpty, ["speed", "curvature", "torsion"].contains(name), case .map(let map) = args[0] {
                return .map(try curveFunction(name, of: map, source: source))
            }
            return try derivative(name, args, named: named, source: source, depth: depth)
        }
        guard named.isEmpty else { throw fail("'\(name)' does not accept named arguments.", source) }
        func count(_ n: Int) throws {
            guard args.count == n else { throw fail("'\(name)' expects \(n) arguments.", source) }
        }
        switch name {
        case "Euclidean":
            try count(1)
            let n = try scalar(args[0], source)
            guard n >= 1, n <= 1024, n.rounded() == n else { throw fail("Euclidean dimension must be an integer in 1...1024.", source) }
            return .manifold(GeometryManifold(name: "", dimension: Int(n), isEuclidean: true))
        case "cartesian":
            try count(1)
            guard case .manifold(let m) = args[0], m.isEuclidean, !m.name.isEmpty else {
                throw fail("cartesian requires a named Euclidean manifold.", source)
            }
            return .chart(GeometryAtlas.canonicalChart(of: m))
        case "interval":
            try count(2)
            let lower = try scalar(args[0], source), upper = try scalar(args[1], source)
            guard lower < upper else { throw fail("An interval needs its lower end first.", source) }
            return .interval(GeometryInterval(lower: lower, upper: upper))
        case "coordinates":
            try count(2)
            guard case .chart(let chart) = args[0] else { throw fail("coordinates requires an explicit chart.", source) }
            let coords = try numbers(args[1], source)
            try inRange(coords, chart: chart, source: source)
            return .point(GeometryPoint(manifold: chart.manifold, chart: chart.name, coordinates: coords))
        case "components":
            try count(2)
            guard case .chart(let chart) = args[0] else { throw fail("components requires a chart.", source) }
            switch args[1] {
            case .point(let p):
                return .array(try convert(p, to: chart, source: source, depth: depth).coordinates.map(GeometryValue.real))
            case .vector(let v):
                return .array(try convert(v, to: chart, source: source, depth: depth).components.map(GeometryValue.real))
            default: throw fail("components requires a point or a tangent vector.", source)
            }
        case "convert":
            try count(2)
            guard case .chart(let chart) = args[0] else { throw fail("convert requires a chart.", source) }
            switch args[1] {
            case .point(let p): return .point(try convert(p, to: chart, source: source, depth: depth))
            case .vector(let v): return .vector(try convert(v, to: chart, source: source, depth: depth))
            default: throw fail("convert requires a point or a tangent vector.", source)
            }
        case "tangentVector":
            try count(3)
            guard case .chart(let chart) = args[0], case .point(let p) = args[1],
                  p.manifold == chart.manifold, p.chart == chart.name else {
                throw fail("A tangent vector requires a chart and base point in that chart.", source)
            }
            let components = try numbers(args[2], source)
            guard components.count == chart.coordinates.count else { throw fail("Tangent-vector dimension mismatch.", source) }
            return .vector(GeometryVector(basePoint: p, components: components))
        case "norm":
            try count(1)
            guard case .vector(let vector) = args[0] else { throw fail("norm requires a tangent vector.", source) }
            return .real(try euclidean(vector, source: source, depth: depth).components.reduce(0) { hypot($0, $1) })
        case "dot":
            try count(2)
            guard case .vector(let v) = args[0], case .vector(let w) = args[1] else {
                throw fail("dot requires two tangent vectors.", source)
            }
            let a = try euclidean(v, source: source, depth: depth), b = try euclidean(w, source: source, depth: depth)
            // The same point reached through different charts can differ by rounding.
            guard a.basePoint.chart == b.basePoint.chart, zip(a.basePoint.coordinates, b.basePoint.coordinates).allSatisfy({
                abs($0 - $1) <= 1e-12 * max(1, abs($0), abs($1))
            }) else { throw fail("dot requires vectors at the same point.", source) }
            return .real(zip(a.components, b.components).reduce(0) { $0 + $1.0 * $1.1 })
        case "complexStructure":
            // Gray's J: the quarter turn counterclockwise.
            try count(1)
            guard case .vector(let vector) = args[0] else { throw fail("complexStructure requires a tangent vector.", source) }
            let v = try euclidean(vector, source: source, depth: depth)
            guard v.components.count == 2 else { throw fail("complexStructure is defined in the plane.", source) }
            return .vector(GeometryVector(basePoint: v.basePoint, components: [-v.components[1], v.components[0]]))
        case "metricMatrix":
            try count(2)
            guard case .chart(let chart) = args[0], case .point(let point) = args[1] else {
                throw fail("metricMatrix requires a chart and a point.", source)
            }
            let base = try convert(point, to: chart, source: source, depth: depth)
            let basis = try chart.coordinates.indices.map { index in
                try euclidean(GeometryVector(basePoint: base, components: chart.coordinates.indices.map { $0 == index ? 1 : 0 }),
                              source: source, depth: depth).components
            }
            return .array(basis.map { row in
                .array(basis.map { column in .real(zip(row, column).reduce(0) { $0 + $1.0 * $1.1 }) })
            })
        case "arcLength":
            try count(3)
            guard case .map(let map) = args[0] else { throw fail("arcLength requires a curve and two parameter values.", source) }
            return .real(try arcLength(map, from: scalar(args[1], source), to: scalar(args[2], source), source: source))
        case "sin", "cos", "tan", "asin", "acos", "atan", "sinh", "cosh", "tanh", "sqrt", "exp", "log", "abs", "atan2":
            try count(name == "atan2" ? 2 : 1)
            for argument in args { _ = try scalar(argument, source) }
            guard let symbol = GeometryBuiltins.symbol(named: name), let value = try number(symbol, args, source) else {
                throw fail("Unsupported operation '\(name)'.", source)
            }
            return value
        default: throw fail("Unsupported operation '\(name)'.", source)
        }
    }

    /// A vector in the Cartesian chart, where the Euclidean metric is the identity.
    func euclidean(_ vector: GeometryVector, source: SourceLocation, depth: Int) throws -> GeometryVector {
        guard let chart = atlas.canonicalChart(containing: vector.basePoint.manifold) else {
            throw fail("\(vector.basePoint.manifold) has no metric; only Euclidean spaces have one so far.", source)
        }
        return try convert(vector, to: chart, source: source, depth: depth)
    }

    func derivative(_ name: String, _ args: [GeometryValue], named: [String: GeometryValue],
                    source: SourceLocation, depth: Int) throws -> GeometryValue {
        if name == "jacobian", args.count == 2, named.isEmpty, case .map(let map) = args[0], case .array = args[1] {
            let point = try numbers(args[1], source)
            guard point.count == map.parameters.count else { throw fail("Map '\(map.name)' argument count mismatch.", source) }
            return .array(try exactJacobian(map, at: point, source: source, depth: depth).map { .array($0.map(GeometryValue.real)) })
        }
        guard args.count == 2, case .map(let map) = args[0],
              map.parameters.count == 1, isReal(map.parameters[0].domain, values: map.captures),
              Set(named.keys).isSubset(of: ["step"]) else {
            throw fail("\(name) requires a map of one real parameter, its parameter value, and optional step=h.", source)
        }
        let t = try scalar(args[1], source)
        // An explicit step asks for the numerical estimate.
        if named["step"] == nil, let exact = try exactDerivative(name, map, at: t, source: source, depth: depth) { return exact }
        guard !["acceleration", "unitTangent", "torsion"].contains(name) else {
            throw fail("'\(name)' needs a curve with a coordinate formula and a symbolic engine.", source)
        }
        let defaultStep = pow(Double.ulpOfOne, name == "curvature" ? 0.25 : 1.0/3.0) * max(1,abs(t))
        let h = try scalar(named["step"] ?? .real(defaultStep), source)
        guard h > 0, (t+h).isFinite, (t-h).isFinite, t+h > t, t-h < t else {
            throw fail("Derivative step must produce finite distinct sample parameters.", source)
        }
        let center = try invoke(map, [.real(t)], source: source, depth: depth+1)
        let before = try invoke(map, [.real(t-h)], source: source, depth: depth+1)
        let after = try invoke(map, [.real(t+h)], source: source, depth: depth+1)
        let base: GeometryPoint?
        let c: [Double], a: [Double], b: [Double]
        if case .real(let cv) = center, case .real(let av) = before, case .real(let bv) = after {
            base = nil; c = [cv]; a = [av]; b = [bv]
        } else if case .point(let cp) = center, case .point(let ap) = before, case .point(let bp) = after,
                  cp.chart == ap.chart, cp.chart == bp.chart, cp.manifold == ap.manifold,
                  cp.manifold == bp.manifold {
            base = cp; c = cp.coordinates; a = ap.coordinates; b = bp.coordinates
        } else {
            throw fail("Derivative requires real results or points in one chart.", source)
        }
        guard c.count == a.count, c.count == b.count else {
            throw fail("Derivative sample dimensions do not agree.", source)
        }
        let first = zip(a,b).map { ($1-$0) / (2*h) }
        guard first.allSatisfy(\.isFinite) else { throw fail("Numerical derivative overflow.", source) }
        if name == "jacobian" { return .array(first.map { .array([.real($0)]) }) }
        if name == "differential" {
            return .differential(GeometryDifferential(map: map.name, parameter: t, target: base,
                matrix: first.map { [$0] }, method: "central-difference/binary64", step: h))
        }
        guard let base else { throw fail("\(name) requires a point-valued curve.", source) }
        if name == "velocity" {
            return .vector(GeometryVector(basePoint: base, components: first))
        }
        guard base.chart == atlas.canonicalChart(containing: base.manifold)?.name else {
            throw fail("\(name) currently requires the canonical chart and metric of a Euclidean manifold.", source)
        }
        let speed = first.reduce(0) { hypot($0,$1) }
        guard speed.isFinite else { throw fail("Speed overflow.", source) }
        if name == "speed" { return .real(speed) }
        // A symmetric secant can conceal a zero-speed cusp. Require a resolvable
        // local first derivative relative to the sampled displacement scale.
        let scale = zip(a,b).map { abs($0)+abs($1) }.max() ?? 1
        guard case .point(let halfBefore) = try invoke(map, [.real(t-h/2)], source: source, depth: depth+1),
              case .point(let halfAfter) = try invoke(map, [.real(t+h/2)], source: source, depth: depth+1),
              halfBefore.chart == base.chart, halfAfter.chart == base.chart,
              halfBefore.manifold == base.manifold, halfAfter.manifold == base.manifold,
              halfBefore.coordinates.count == first.count, halfAfter.coordinates.count == first.count else {
            throw fail("Curvature requires point-valued samples.", source)
        }
        let discrepancy = first.indices.reduce(0.0) {
            hypot($0, first[$1] - (halfAfter.coordinates[$1]-halfBefore.coordinates[$1])/h)
        }
        guard speed > max(max(1,scale) * 1e-10, 2*discrepancy) else {
            throw fail("Curvature is unresolved at zero or numerically negligible speed.", source)
        }
        let second = c.indices.map { ((b[$0]-c[$0])-(c[$0]-a[$0])) / (h*h) }
        let numerator: Double
        if first.count == 2 {
            numerator = first[0]*second[1] - first[1]*second[0]
        } else if first.count == 3 {
            numerator = hypot(hypot(first[1]*second[2]-first[2]*second[1],
                                     first[2]*second[0]-first[0]*second[2]),
                                     first[0]*second[1]-first[1]*second[0])
        } else { throw fail("Reference curve curvature supports Euclidean dimensions 2 and 3.", source) }
        let curvature = numerator / (speed*speed*speed)
        guard curvature.isFinite else { throw fail("Numerical curvature is not finite.", source) }
        return .real(curvature)
    }

    func plot(_ args: [GeometryValue], named: [String: GeometryValue], source: SourceLocation, depth: Int) throws -> GeometryValue {
        guard args.count == 1, case .map(let map) = args[0],
              map.parameters.count == 1, isReal(map.parameters[0].domain, values: map.captures),
              Set(named.keys).isSubset(of: ["window", "samples"]), let windowValue = named["window"] else {
            throw fail("plot requires a one-real-parameter map and window=[a,b]; optional samples=n.", source)
        }
        let window = try numbers(windowValue, source)
        let sampleCount = try scalar(named["samples"] ?? .real(64), source)
        guard window.count == 2, window[0] < window[1],
              sampleCount >= 2, sampleCount <= 10000, sampleCount.rounded() == sampleCount else {
            throw fail("Invalid plot window or sample count (2...10000).", source)
        }
        var parameters: [Double] = [], points: [GeometryPoint] = []
        for i in 0..<Int(sampleCount) {
            try Task.checkCancellation()
            let fraction = Double(i) / (sampleCount - 1)
            let t = (1-fraction)*window[0] + fraction*window[1]
            guard case .point(let p) = try invoke(map, [.real(t)], source: source, depth: depth + 1) else {
                throw fail("plot currently requires a point-valued curve.", source)
            }
            if let first = points.first, first.chart != p.chart || first.manifold != p.manifold {
                throw fail("A sampled plot must use one coordinate representation.", source)
            }
            parameters.append(t); points.append(p)
        }
        return .plot(GeometryPlot(map: map.name, parameters: parameters,
                                  points: points, backend: "swift-reference/binary64"))
    }
}
