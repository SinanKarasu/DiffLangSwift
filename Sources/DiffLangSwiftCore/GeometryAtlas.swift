import Foundation

/// An open subset U ⊂ M, given by a condition in the coordinates of a chart on M.
public struct GeometryRegion: Hashable, Codable, Sendable {
    public let parent: String
    /// A `Bool`-valued function on a chart of the parent.
    public let condition: GeometryMap
}

/// A change of coordinates between two charts of one manifold. Each map gives one
/// target coordinate as a function on the source chart.
public struct GeometryTransition: Hashable, Codable, Sendable {
    public let source: ManifoldChart
    public let target: ManifoldChart
    public let forward: [GeometryMap]
    public let inverse: [GeometryMap]?
    /// Sample points at which the ranges and the inverse were confirmed. This is
    /// evidence, not a proof.
    public let checkedPoints: Int
}

/// An open interval of parameter values.
public struct GeometryInterval: Hashable, Codable, Sendable {
    public let lower: Double
    public let upper: Double
}

/// What the program has declared so far about manifolds and their coordinates.
/// Unlike a map's captured values, this is not lexical: a function on one chart
/// accepts points given in a chart that was declared later.
struct GeometryAtlas {
    struct Step {
        let maps: [GeometryMap]
        let source: ManifoldChart
        let target: ManifoldChart
    }

    private var manifolds: [String: GeometryManifold] = [:]
    private var charts: [String: ManifoldChart] = [:]
    private(set) var transitions: [GeometryTransition] = []

    mutating func insert(_ value: GeometryValue) {
        switch value {
        case .manifold(let manifold): manifolds[manifold.name] = manifold
        case .chart(let chart): charts[chart.name] = chart
        case .transition(let transition): transitions.append(transition)
        default: break
        }
    }

    func manifold(_ name: String) -> GeometryManifold? { manifolds[name] }

    /// `name` followed by the manifolds that contain it, innermost first.
    func enclosing(_ name: String) -> [String] {
        var names = [name]
        while let region = manifolds[names.last!]?.region { names.append(region.parent) }
        return names
    }

    func isWithin(_ name: String, _ other: String) -> Bool { enclosing(name).contains(other) }

    static func canonicalName(_ manifold: String) -> String { "cartesian(\(manifold))" }

    static func canonicalChart(of manifold: GeometryManifold) -> ManifoldChart {
        // Gray's names in the plane and in space; numbered ones beyond that.
        let names = manifold.dimension <= 3
            ? Array(["x", "y", "z"].prefix(manifold.dimension))
            : (0..<manifold.dimension).map { "x\($0)" }
        return ManifoldChart(name: canonicalName(manifold.name), manifold: manifold.name,
                             coordinates: names.map { ChartCoordinate(name: $0, lowerBound: nil, upperBound: nil) },
                             source: .unknown)
    }

    /// The Cartesian chart of the Euclidean space containing `manifold`, if any.
    func canonicalChart(containing manifold: String) -> ManifoldChart? {
        guard let root = manifolds[enclosing(manifold).last!], root.isEuclidean else { return nil }
        return Self.canonicalChart(of: root)
    }

    func chart(_ name: String) -> ManifoldChart? {
        if let chart = charts[name] { return chart }
        return manifolds.values.first { $0.isEuclidean && Self.canonicalName($0.name) == name }
            .map(Self.canonicalChart)
    }

    /// The shortest chain of declared coordinate changes, empty for equal charts.
    func route(from source: ManifoldChart, to target: ManifoldChart) -> [Step]? {
        var paths = [source.name: [Step]()], queue = [source.name]
        while !queue.isEmpty {
            let name = queue.removeFirst(), path = paths[name]!
            if name == target.name { return path }
            for transition in transitions {
                var step: Step?
                if transition.source.name == name {
                    step = Step(maps: transition.forward, source: transition.source, target: transition.target)
                } else if transition.target.name == name, let inverse = transition.inverse {
                    step = Step(maps: inverse, source: transition.target, target: transition.source)
                }
                if let step, paths[step.target.name] == nil {
                    paths[step.target.name] = path + [step]
                    queue.append(step.target.name)
                }
            }
        }
        return nil
    }
}

// MARK: Points and vectors in different charts

extension GeometryEvaluator {
    /// The same point in another chart's coordinates.
    func convert(_ point: GeometryPoint, to target: ManifoldChart, source: SourceLocation, depth: Int) throws -> GeometryPoint {
        guard point.chart != target.name else { return point }
        return try follow(route(from: point.chart, to: target, source: source), from: point, source: source, depth: depth)
    }

    /// The same tangent vector in another chart's coordinate basis.
    func convert(_ vector: GeometryVector, to target: ManifoldChart, source: SourceLocation, depth: Int) throws -> GeometryVector {
        var vector = vector
        guard vector.basePoint.chart != target.name else { return vector }
        for step in try route(from: vector.basePoint.chart, to: target, source: source) {
            let matrix = try jacobian(of: step, at: vector.basePoint, source: source, depth: depth)
            vector = GeometryVector(
                basePoint: try follow([step], from: vector.basePoint, source: source, depth: depth),
                components: matrix.map { zip($0, vector.components).reduce(0) { $0 + $1.0 * $1.1 } })
        }
        return vector
    }

    func contains(_ point: GeometryPoint, in manifold: String, source: SourceLocation, depth: Int) throws -> Bool {
        if atlas.isWithin(point.manifold, manifold) { return true }
        guard depth < 128 else { throw fail("Map evaluation depth exceeded.", source) }
        guard let region = atlas.manifold(manifold)?.region, let chart = region.condition.chart,
              try contains(point, in: region.parent, source: source, depth: depth + 1) else { return false }
        let represented = try convert(point, to: chart, source: source, depth: depth + 1)
        return try invoke(region.condition, [.point(represented)], source: source, depth: depth + 1) == .boolean(true)
    }

    private func route(from name: String, to target: ManifoldChart, source: SourceLocation) throws -> [GeometryAtlas.Step] {
        guard let chart = atlas.chart(name), let route = atlas.route(from: chart, to: target) else {
            throw fail("No declared transition leads from chart '\(name)' to '\(target.name)'.", source)
        }
        return route
    }

    private func follow(_ steps: [GeometryAtlas.Step], from point: GeometryPoint,
                        source: SourceLocation, depth: Int) throws -> GeometryPoint {
        var point = point
        for step in steps {
            guard try contains(point, in: step.target.manifold, source: source, depth: depth + 1) else {
                throw fail("The point \(point.coordinates) in '\(point.chart)' lies outside \(step.target.manifold), "
                           + "so chart '\(step.target.name)' does not cover it.", source)
            }
            let coordinates = try evaluate(step.maps, at: point.coordinates, source: source, depth: depth + 1)
            try inRange(coordinates, chart: step.target, source: source)
            point = GeometryPoint(manifold: step.target.manifold, chart: step.target.name, coordinates: coordinates)
        }
        return point
    }

    private func evaluate(_ maps: [GeometryMap], at coordinates: [Double], source: SourceLocation, depth: Int) throws -> [Double] {
        try maps.map { try scalar(invoke($0, coordinates.map(GeometryValue.real), source: source, depth: depth), source) }
    }

    private func jacobian(of step: GeometryAtlas.Step, at point: GeometryPoint,
                          source: SourceLocation, depth: Int) throws -> [[Double]] {
        let names = step.source.coordinates.map(\.name)
        if let symbolics, let formulas = try? step.maps.map({ try lowering.scalar($0) }),
           let partials = try? formulas.map({ formula in
               try names.map { try symbolics.derivative(of: formula, withRespectTo: $0) }
           }),
           let kernel = try? ScalarKernel(outputs: partials.flatMap { $0 }, parameters: names) {
            guard let values = kernel.evaluate(point.coordinates) else {
                throw fail("The change of coordinates to '\(step.target.name)' has no derivative at this point.", source)
            }
            return stride(from: 0, to: values.count, by: names.count).map { Array(values[$0..<$0 + names.count]) }
        }
        let columns = try names.indices.map { index -> [Double] in
            let h = pow(Double.ulpOfOne, 1.0 / 3) * max(1, abs(point.coordinates[index]))
            var before = point.coordinates, after = point.coordinates
            before[index] -= h
            after[index] += h
            return zip(try evaluate(step.maps, at: before, source: source, depth: depth + 1),
                       try evaluate(step.maps, at: after, source: source, depth: depth + 1)).map { ($1 - $0) / (2 * h) }
        }
        return step.maps.indices.map { row in columns.map { $0[row] } }
    }
}

// MARK: Declarations

extension GeometryEvaluator {
    /// A function on a chart. It keeps only the outside values its body mentions.
    func chartFunction(_ name: String, on chart: ManifoldChart, codomain: String, body: SemanticNode,
                       sourceMap: SemanticSourceMap, values: [String: GeometryValue]) throws -> GeometryMap {
        let coordinates = Set(chart.coordinates.map(\.name))
        try validate(body, sourceMap: sourceMap, names: Set(values.keys).union(coordinates))
        let mentioned = body.variableNames.subtracting(coordinates)
        return GeometryMap(name: name, parameters: chart.coordinates.map { GeometryParameter(name: $0.name, domain: "Real") },
                           codomain: codomain, chart: chart, body: body, sourceMap: sourceMap,
                           captures: values.filter { mentioned.contains($0.key) })
    }

    func transition(from source: ManifoldChart, to target: ManifoldChart, maps: SemanticNode,
                    sourceMap: SemanticSourceMap, values: [String: GeometryValue],
                    location: SourceLocation) throws -> GeometryTransition {
        guard source.name != target.name,
              atlas.enclosing(source.manifold).last == atlas.enclosing(target.manifold).last else {
            throw fail("A transition needs two different charts on the same manifold.", location)
        }
        guard !atlas.transitions.contains(where: {
            Set([$0.source.name, $0.target.name]) == Set([source.name, target.name])
        }) else { throw fail("These charts already have a transition; give both directions with 'inverse'.", location) }
        guard case .application(SemanticSymbols.list, let directions) = maps else {
            throw fail("Malformed transition.", location)
        }
        func components(_ direction: Int, on chart: ManifoldChart, giving other: ManifoldChart) throws -> [GeometryMap] {
            guard case .application(SemanticSymbols.list, let bodies) = directions[direction],
                  bodies.count == other.coordinates.count else {
                throw fail("Give one expression in brackets for each of the \(other.coordinates.count) coordinates of '\(other.name)'.",
                           sourceMap.nearestSpan(at: SemanticNodePath([direction]))?.start ?? location)
            }
            return try bodies.enumerated().map { index, body in
                try chartFunction("\(other.name).\(other.coordinates[index].name)", on: chart, codomain: "Real", body: body,
                                  sourceMap: sourceMap.subtree(at: SemanticNodePath([direction, index])), values: values)
            }
        }
        let forward = try components(0, on: source, giving: target)
        let inverse = directions.count > 1 ? try components(1, on: target, giving: source) : nil
        let checked = try check(forward, inverse, from: source, to: target, location: location)
        return GeometryTransition(source: source, target: target, forward: forward, inverse: inverse, checkedPoints: checked)
    }

    /// Tries the change of coordinates at points spread over the source chart. A
    /// wrong branch, such as an angle from atan2 in a chart with φ in (0, 2π), is
    /// caught here instead of giving wrong coordinates later.
    private func check(_ forward: [GeometryMap], _ inverse: [GeometryMap]?, from source: ManifoldChart,
                       to target: ManifoldChart, location: SourceLocation) throws -> Int {
        // Each chart covers its whole manifold, so a point can only miss the target
        // when the source manifold is not contained in the target's.
        let mustLand = atlas.isWithin(source.manifold, target.manifold)
        func show(_ values: [Double], _ chart: ManifoldChart) -> String {
            zip(chart.coordinates, values).map { "\($0.name) = \(String(format: "%.4g", $1))" }.joined(separator: ", ")
        }
        var checked = 0
        for start in source.samplePoints(count: 64) {
            let end: [Double]
            do {
                end = try evaluate(forward, at: start, source: location, depth: 0)
                try inRange(end, chart: target, source: location)
                let regions = atlas.enclosing(source.manifold).compactMap { atlas.manifold($0)?.region }
                for region in regions where region.condition.chart?.name == target.name {
                    guard try invoke(region.condition, end.map(GeometryValue.real), source: location, depth: 0) == .boolean(true) else {
                        throw fail("The result is outside \(source.manifold).", location)
                    }
                }
            } catch let error as GeometricDialectError {
                guard mustLand else { continue }
                throw fail("The transition fails at \(show(start, source)): \(error.message)", location)
            }
            if let inverse {
                let back: [Double]
                do { back = try evaluate(inverse, at: end, source: location, depth: 0) } catch let error as GeometricDialectError {
                    throw fail("The inverse fails at \(show(end, target)): \(error.message)", location)
                }
                guard zip(start, back).allSatisfy({ abs($0 - $1) <= 1e-7 * max(1, abs($0)) }) else {
                    throw fail("The inverse does not undo the transition: \(show(start, source)) goes to "
                               + "\(show(end, target)), which comes back as \(show(back, source)).", location)
                }
            }
            checked += 1
        }
        guard checked > 0 else {
            throw fail("No sampled point of '\(source.name)' lands in the range of '\(target.name)'.", location)
        }
        return checked
    }
}

private extension ManifoldChart {
    /// A fixed, evenly spread set of points inside the coordinate ranges.
    func samplePoints(count: Int) -> [[Double]] {
        // The additive recurrence whose base solves b^(d+1) = b + 1.
        let dimension = Double(coordinates.count)
        var base = 2.0
        for _ in 0..<32 { base = pow(1 + base, 1 / (dimension + 1)) }
        return (1...count).map { index in
            coordinates.enumerated().map { axis, coordinate in
                let u = (0.5 + Double(index) * pow(base, -Double(axis + 1))).truncatingRemainder(dividingBy: 1)
                switch (coordinate.lowerBound, coordinate.upperBound) {
                case (let lower?, let upper?): return lower + u * (upper - lower)
                case (let lower?, nil): return lower - 2 * log(1 - u)
                case (nil, let upper?): return upper + 2 * log(1 - u)
                case (nil, nil): return u > 0 ? log(u / (1 - u)) : 0
                }
            }
        }
    }
}

extension SemanticNode {
    var variableNames: Set<String> {
        switch self {
        case .variable(let variable): [variable.name]
        case .application(_, let arguments): arguments.reduce(into: []) { $0.formUnion($1.variableNames) }
        case .attributed(let value, let attributes):
            attributes.reduce(into: value.variableNames) { $0.formUnion($1.value.variableNames) }
        case .binding(_, _, let body): body.variableNames
        case .literal, .symbol, .opaque: []
        }
    }
}
