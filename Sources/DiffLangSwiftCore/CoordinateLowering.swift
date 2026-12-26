import Foundation

/// Symbolic operations the geometry runtime needs from a computer algebra system.
/// Without one, curve derivatives fall back to central differences.
public protocol GeometrySymbolics: Sendable {
    func derivative(of expression: SemanticNode, withRespectTo variable: String) throws -> SemanticNode
    /// An equal expression, in a form chosen by the engine.
    func simplified(_ expression: SemanticNode) throws -> SemanticNode
}

/// Why a map has no coordinate formula. Such a map can still be evaluated.
struct CoordinateLoweringError: Error {
    let reason: String
}

/// Rewrites a map as real formulas in its own parameters, by substituting the maps,
/// constants and coordinate changes it uses.
struct CoordinateLowering {
    enum Value {
        case scalar(SemanticNode)
        case list([Value])
        case point(ManifoldChart, [SemanticNode])
        /// The second part holds the parameters a family has already been given.
        case map(GeometryMap, [String: Value])
        case chart(ManifoldChart)
    }

    let atlas: GeometryAtlas
    let arithmetic: any GeometryArithmetic

    /// The formula of a real-valued map.
    func scalar(_ map: GeometryMap) throws -> SemanticNode {
        guard case .scalar(let node) = try value(of: map) else { throw unsupported("'\(map.name)' is not real-valued") }
        return node
    }

    func value(of map: GeometryMap) throws -> Value {
        try call(map, map.parameters.map { .scalar(.variable($0.name)) }, depth: 0)
    }

    func convert(_ coordinates: [SemanticNode], from chart: ManifoldChart, to target: ManifoldChart) throws -> [SemanticNode] {
        guard let route = atlas.route(from: chart, to: target) else {
            throw unsupported("no transition leads from '\(chart.name)' to '\(target.name)'")
        }
        return try route.reduce(coordinates) { current, step in
            try step.maps.map { try scalar(call($0, current.map(Value.scalar), depth: 0)) }
        }
    }

    private func call(_ map: GeometryMap, given: [String: Value] = [:], _ arguments: [Value], depth: Int) throws -> Value {
        guard depth < 64 else { throw unsupported("maps are nested too deeply") }
        var actual = arguments
        if let chart = map.chart, arguments.count == 1, case .point(let own, let coordinates) = arguments[0] {
            actual = try convert(coordinates, from: own, to: chart).map(Value.scalar)
        }
        guard actual.count == map.parameters.count else { throw unsupported("argument count mismatch") }
        let names = map.parameters.map(\.name)
        guard !names.contains(where: { GeometryBuiltins.constant(named: $0) != nil }) else {
            throw unsupported("a parameter is named like the constant π")
        }
        let local = given.merging(zip(names, actual)) { $1 }
        if let member = map.member() { return .map(member, local) }
        return try lower(map.body, local: local, captures: map.captures, depth: depth)
    }

    private func lower(_ node: SemanticNode, local: [String: Value], captures: [String: GeometryValue], depth: Int) throws -> Value {
        func lowered(_ node: SemanticNode) throws -> Value { try lower(node, local: local, captures: captures, depth: depth) }
        switch node {
        case .literal(.integer), .literal(.real): return .scalar(node)
        case .attributed(let value, let attributes):
            guard attributes.allSatisfy({ $0.key.dictionary == "metadata" }) else { throw unsupported("named arguments") }
            return attributes.isEmpty ? try lowered(value) : .scalar(node)
        case .variable(let variable):
            if let value = local[variable.name] { return value }
            if let value = captures[variable.name] { return try embed(value) }
            guard GeometryBuiltins.constant(named: variable.name) != nil else { throw unsupported("the name '\(variable.name)'") }
            return .scalar(node)
        case .application(SemanticSymbols.list, let entries): return .list(try entries.map(lowered))
        case .application(SemanticSymbols.collectionIndex, let operands):
            guard operands.count == 2, case .list(let entries) = try lowered(operands[0]),
                  case .literal(.integer(let digits)) = operands[1], let index = Int(digits), entries.indices.contains(index) else {
                throw unsupported("an index that is not a constant")
            }
            return entries[index]
        case .application(SemanticSymbols.geometryApply, let operands):
            guard let callee = operands.first, case .map(let map, let given) = try lowered(callee) else { throw unsupported("a native operation") }
            return try call(map, given: given, operands.dropFirst().map(lowered), depth: depth + 1)
        case .application(let symbol, let operands):
            // A parameter can reuse a built-in name, which makes such a call invalid.
            let name = GeometryBuiltins.name(of: symbol)
            if let name, local[name] != nil || captures[name] != nil { throw unsupported("the shadowed name '\(name)'") }
            let values = try operands.map(lowered)
            switch (name, values.first, values.count) {
            case ("coordinates", .chart(let chart), 2):
                guard case .list(let entries) = values[1], entries.count == chart.coordinates.count else { break }
                return .point(chart, try entries.map(scalar))
            case ("components", .chart(let chart), 2), ("convert", .chart(let chart), 2):
                guard case .point(let own, let coordinates) = values[1] else { break }
                let converted = try convert(coordinates, from: own, to: chart)
                return name == "convert" ? .point(chart, converted) : .list(converted.map(Value.scalar))
            default:
                guard symbol.dictionary == "arithmetic" || symbol.dictionary == "elementary" else { break }
                return .scalar(.application(operator: symbol, arguments: try values.map(scalar)))
            }
            throw unsupported("the operation '\(name ?? symbol.name)'")
        case .literal, .symbol, .binding, .opaque: throw unsupported("a value that is not a real number")
        }
    }

    private func scalar(_ value: Value) throws -> SemanticNode {
        guard case .scalar(let node) = value else { throw unsupported("a value that is not a real number") }
        return node
    }

    private func embed(_ value: GeometryValue) throws -> Value {
        switch value {
        case .array(let entries): return .list(try entries.map(embed))
        case .map(let map): return .map(map, [:])
        case .chart(let chart): return .chart(chart)
        case .point(let point):
            guard let chart = atlas.chart(point.chart) else { throw unsupported("a point in an unknown chart") }
            return .point(chart, try point.coordinates.map { try scalar(embed(.real($0))) })
        default:
            guard let formula = arithmetic.formula(of: value) else { throw unsupported("a captured value of this kind") }
            return .scalar(formula)
        }
    }

    private func unsupported(_ reason: String) -> CoordinateLoweringError { CoordinateLoweringError(reason: reason) }
}
