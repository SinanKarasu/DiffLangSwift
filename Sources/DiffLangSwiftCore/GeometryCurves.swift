import Foundation

/// Exact calculus for maps with a coordinate formula. Formulas are differentiated
/// symbolically, then evaluated in binary64.
extension GeometryEvaluator {
    /// A map of one real parameter as formulas, with its derivatives.
    private struct Curve {
        let symbolics: any GeometrySymbolics
        let parameter: String
        let lowering: CoordinateLowering
        /// Nil for a real-valued map, whose one formula is its value.
        let chart: ManifoldChart?
        let coordinates: [SemanticNode]

        func derivatives(of coordinates: [SemanticNode], upTo order: Int) throws -> [[SemanticNode]] {
            var result: [[SemanticNode]] = []
            for _ in 0..<order {
                result.append(try (result.last ?? coordinates).map { try symbolics.derivative(of: $0, withRespectTo: parameter) })
            }
            return result
        }

        /// The coordinates in which the Euclidean metric is the identity matrix.
        func euclidean() throws -> (chart: ManifoldChart, coordinates: [SemanticNode]) {
            guard let chart, let canonical = lowering.atlas.canonicalChart(containing: chart.manifold) else {
                throw CoordinateLoweringError(reason: "its values are not points of a Euclidean space")
            }
            return (canonical, try lowering.convert(coordinates, from: chart, to: canonical))
        }

        func compile(_ formulas: [SemanticNode]) throws -> ScalarKernel {
            try ScalarKernel(outputs: formulas, parameters: [parameter])
        }
    }

    private func curve(_ map: GeometryMap, symbolics: any GeometrySymbolics) throws -> Curve {
        let parameter = map.parameters[0].name
        switch try lowering.value(of: map) {
        case .scalar(let node): return Curve(symbolics: symbolics, parameter: parameter, lowering: lowering, chart: nil, coordinates: [node])
        case .point(let chart, let nodes):
            return Curve(symbolics: symbolics, parameter: parameter, lowering: lowering, chart: chart, coordinates: nodes)
        default: throw CoordinateLoweringError(reason: "its values are neither real numbers nor points")
        }
    }

    /// Numerator and squared speed of speed, curvature or torsion, simplified apart
    /// so that a factor which vanishes at a singular point is not cancelled.
    private func formula(_ name: String, _ curve: Curve) throws -> SemanticNode {
        typealias S = SemanticSymbols
        func sum(_ terms: [SemanticNode]) -> SemanticNode {
            terms.dropFirst().reduce(terms[0]) { .application(S.arithmeticAdd, $0, $1) }
        }
        func times(_ a: SemanticNode, _ b: SemanticNode) -> SemanticNode { .application(S.arithmeticMultiply, a, b) }
        func minus(_ a: SemanticNode, _ b: SemanticNode) -> SemanticNode { .application(S.arithmeticSubtract, a, b) }
        func dot(_ a: [SemanticNode], _ b: [SemanticNode]) -> SemanticNode { sum(zip(a, b).map(times)) }
        func simple(_ node: SemanticNode) throws -> SemanticNode { try curve.symbolics.simplified(node) }

        let coordinates = try curve.euclidean().coordinates
        let d = try curve.derivatives(of: coordinates, upTo: name == "speed" ? 1 : name == "curvature" ? 2 : 3)
        let speedSquared = try simple(dot(d[0], d[0]))
        if name == "speed" { return .application(S.elementarySquareRoot, speedSquared) }
        let cubed = SemanticNode.application(S.arithmeticPower, speedSquared,
            .application(S.arithmeticDivide, .integer(3), .integer(2)))
        if name == "curvature", coordinates.count == 2 {
            return .application(S.arithmeticDivide,
                                try simple(minus(times(d[0][0], d[1][1]), times(d[0][1], d[1][0]))), cubed)
        }
        guard coordinates.count == 3 else {
            throw CoordinateLoweringError(reason: name == "torsion" ? "torsion needs a curve in space"
                                                                    : "curvature supports the plane and space")
        }
        let cross = [(1, 2), (2, 0), (0, 1)].map { i, j in minus(times(d[0][i], d[1][j]), times(d[0][j], d[1][i])) }
        let crossSquared = try simple(dot(cross, cross))
        return name == "torsion"
            ? .application(S.arithmeticDivide, try simple(dot(cross, d[2])), crossSquared)
            : .application(S.arithmeticDivide, .application(S.elementarySquareRoot, crossSquared), cubed)
    }

    /// `speed(γ)`, `curvature(γ)` or `torsion(γ)` as a function of the parameter.
    func curveFunction(_ name: String, of map: GeometryMap, source: SourceLocation) throws -> GeometryMap {
        try requireRealParameter(name, map, source)
        return try exactly(name, map, source) { symbolics in
            let domain = map.parameters[0].domain
            return GeometryMap(name: "\(name)(\(map.name))", parameters: map.parameters, codomain: "Real", chart: nil,
                               body: try formula(name, curve(map, symbolics: symbolics)), sourceMap: SemanticSourceMap(),
                               captures: map.captures.filter { $0.key == domain })
        }
    }

    /// Nil when this map has no formula or there is no symbolic engine, in which
    /// case the caller may estimate numerically.
    func exactDerivative(_ name: String, _ map: GeometryMap, at t: Double, source: SourceLocation, depth: Int) throws -> GeometryValue? {
        guard let symbolics, let curve = try? curve(map, symbolics: symbolics) else { return nil }
        // Evaluating first checks the parameter's domain and the point's range.
        let center = try invoke(map, [.real(t)], source: source, depth: depth + 1)
        func evaluate(_ formulas: [SemanticNode]) throws -> [Double] {
            guard let values = try curve.compile(formulas).evaluate([t]) else {
                throw fail("'\(name)' is not defined at \(curve.parameter) = \(t).", source)
            }
            return values
        }
        do {
            let first = try curve.derivatives(of: curve.coordinates, upTo: 1)[0]
            switch name {
            case "jacobian": return .array(try evaluate(first).map { .array([.real($0)]) })
            case "differential":
                var target: GeometryPoint?
                if case .point(let point) = center { target = point }
                return .differential(GeometryDifferential(map: map.name, parameter: t, target: target,
                    matrix: try evaluate(first).map { [$0] }, method: "symbolic/binary64", step: 0))
            default: break
            }
            guard case .point(let base) = center else { throw fail("\(name) requires a point-valued curve.", source) }
            if name == "velocity" { return .vector(GeometryVector(basePoint: base, components: try evaluate(first))) }

            let (chart, coordinates) = try curve.euclidean()
            let n = coordinates.count
            let jet = try curve.derivatives(of: coordinates, upTo: 2)
            let values = try evaluate(coordinates + jet[0] + jet[1])
            let point = GeometryPoint(manifold: chart.manifold, chart: chart.name, coordinates: Array(values[..<n]))
            let second = Array(values[(2 * n)...])
            // A second coordinate derivative is a vector only in Cartesian coordinates.
            if name == "acceleration" { return .vector(GeometryVector(basePoint: point, components: second)) }
            let speed = values[n..<2 * n].reduce(0) { hypot($0, $1) }
            if name == "speed" { return .real(speed) }
            // At a cusp such as a cycloid's, rounding leaves a speed near 1e-16.
            guard speed > 1e-12 * max(1, abs(t)) * second.reduce(0, { hypot($0, $1) }), speed > 0 else {
                throw fail("'\(name)' is not defined at \(curve.parameter) = \(t), where the speed is zero.", source)
            }
            if name == "unitTangent" {
                return .vector(GeometryVector(basePoint: point, components: values[n..<2 * n].map { $0 / speed }))
            }
            return .real(try evaluate([formula(name, curve)])[0])
        } catch let error as GeometricDialectError {
            throw error
        } catch let error as CoordinateLoweringError {
            throw fail("'\(name)' is not available for '\(map.name)': \(error.reason).", source)
        } catch {
            return nil // The engine could not differentiate this formula.
        }
    }

    /// The matrix ∂(coordinate)/∂(parameter) of a map of several real parameters.
    func exactJacobian(_ map: GeometryMap, at arguments: [Double], source: SourceLocation, depth: Int) throws -> [[Double]] {
        _ = try invoke(map, arguments.map(GeometryValue.real), source: source, depth: depth + 1)
        return try exactly("jacobian", map, source) { symbolics in
            let formulas: [SemanticNode]
            switch try lowering.value(of: map) {
            case .scalar(let node): formulas = [node]
            case .point(_, let nodes): formulas = nodes
            default: throw CoordinateLoweringError(reason: "its values are neither real numbers nor points")
            }
            let names = map.parameters.map(\.name)
            let partials = try formulas.flatMap { formula in
                try names.map { try symbolics.derivative(of: formula, withRespectTo: $0) }
            }
            guard let values = try ScalarKernel(outputs: partials, parameters: names).evaluate(arguments) else {
                throw fail("'\(map.name)' has no derivative at \(arguments).", source)
            }
            return stride(from: 0, to: values.count, by: names.count).map { Array(values[$0..<$0 + names.count]) }
        }
    }

    /// ∫ speed dt. The end points may lie on the boundary of the parameter interval.
    func arcLength(_ map: GeometryMap, from a: Double, to b: Double, source: SourceLocation) throws -> Double {
        try requireRealParameter("arcLength", map, source)
        if case .interval(let interval) = map.captures[map.parameters[0].domain] {
            guard min(a, b) >= interval.lower, max(a, b) <= interval.upper else {
                throw fail("The end points lie outside the domain of '\(map.name)'.", source)
            }
        }
        let kernel = try exactly("arcLength", map, source) { symbolics in
            let curve = try curve(map, symbolics: symbolics)
            return try curve.compile([formula("speed", curve)])
        }
        var workspace: [Double] = []
        func speed(_ t: Double) throws -> Double {
            guard let value = kernel.evaluate([t], workspace: &workspace) else {
                throw fail("The speed of '\(map.name)' is not defined at \(t).", source)
            }
            return value[0]
        }
        // Adaptive Simpson, started on pieces so that a periodic speed cannot look
        // constant to the first samples.
        func refine(_ a: Double, _ fa: Double, _ m: Double, _ fm: Double, _ b: Double, _ fb: Double,
                    _ whole: Double, _ tolerance: Double, _ depth: Int) throws -> Double {
            try Task.checkCancellation()
            let l = (a + m) / 2, r = (m + b) / 2
            let fl = try speed(l), fr = try speed(r)
            let left = (m - a) / 6 * (fa + 4 * fl + fm), right = (b - m) / 6 * (fm + 4 * fr + fb)
            let change = left + right - whole
            if abs(change) <= 15 * max(tolerance, 4 * .ulpOfOne * abs(whole)) { return left + right + change / 15 }
            guard depth > 0 else { throw fail("The length of '\(map.name)' did not settle near \(m).", source) }
            return try refine(a, fa, l, fl, m, fm, left, tolerance / 2, depth - 1)
                + refine(m, fm, r, fr, b, fb, right, tolerance / 2, depth - 1)
        }
        let pieces = 13
        let nodes = (0...2 * pieces).map { a + (b - a) * Double($0) / Double(2 * pieces) }
        let samples = try nodes.map(speed)
        let scale = abs(b - a) * (samples.max() ?? 0)
        return try stride(from: 0, to: 2 * pieces, by: 2).reduce(0) { total, i in
            let whole = (nodes[i + 2] - nodes[i]) / 6 * (samples[i] + 4 * samples[i + 1] + samples[i + 2])
            return try total + refine(nodes[i], samples[i], nodes[i + 1], samples[i + 1], nodes[i + 2], samples[i + 2],
                                      whole, 1e-13 * scale, 40)
        }
    }

    func requireRealParameter(_ name: String, _ map: GeometryMap, _ source: SourceLocation) throws {
        guard map.parameters.count == 1, isReal(map.parameters[0].domain, values: map.captures) else {
            throw fail("\(name) requires a map of one real parameter.", source)
        }
    }

    /// Runs symbolic work that has no numerical substitute.
    private func exactly<Result>(_ name: String, _ map: GeometryMap, _ source: SourceLocation,
                                 _ body: (any GeometrySymbolics) throws -> Result) throws -> Result {
        guard let symbolics else { throw fail("'\(name)' needs a symbolic engine, which this runtime does not have.", source) }
        do { return try body(symbolics) } catch let error as GeometricDialectError { throw error } catch let error as CoordinateLoweringError {
            throw fail("'\(name)' is not available for '\(map.name)': \(error.reason).", source)
        } catch { throw fail("'\(name)' failed for '\(map.name)': \(error.localizedDescription)", source) }
    }
}
