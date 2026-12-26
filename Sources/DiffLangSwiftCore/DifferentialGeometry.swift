import Foundation

/// Variance follows the convention used throughout DiffLang:
/// `Tensor(r, s)` has `r` contravariant (upper) slots followed by `s`
/// covariant (lower) slots.
public enum Variance: String, Hashable, Codable, Sendable {
    case covariant
    case contravariant

    public var dual: Self {
        self == .covariant ? .contravariant : .covariant
    }

    public var glyph: String {
        self == .covariant ? "_" : "^"
    }
}

public struct TensorIndex: Hashable, Codable, Sendable {
    public var symbol: String
    public var variance: Variance
    public var space: String?
    public var scope: String?

    public init(
        symbol: String,
        variance: Variance,
        space: String? = nil,
        scope: String? = nil
    ) {
        self.symbol = symbol
        self.variance = variance
        self.space = space
        self.scope = scope
    }
}

/// Legacy parser-facing tensor declaration retained while source syntax is
/// redesigned. New semantic passes should use ``GeometricTensorType``.
public struct TensorType: Hashable, Codable, Sendable {
    public var name: String
    public var rank: Int
    public var dimension: Int
    public var indices: [TensorIndex]

    public init(name: String, rank: Int, dimension: Int, indices: [TensorIndex]) {
        self.name = name
        self.rank = rank
        self.dimension = dimension
        self.indices = indices
    }
}

public struct TensorLiteral: Hashable, Codable, Sendable {
    public var symbol: String
    public var indices: [TensorIndex]

    public init(symbol: String, indices: [TensorIndex]) {
        self.symbol = symbol
        self.indices = indices
    }
}

public struct Manifold: Hashable, Codable, Sendable {
    public var name: String
    public var dimension: Int
    public var coordinateSymbols: [String]

    public init(name: String, dimension: Int, coordinateSymbols: [String]) {
        self.name = name
        self.dimension = dimension
        self.coordinateSymbols = coordinateSymbols
    }
}

public enum GeoNode: Hashable, Codable, Sendable {
    case manifold(Manifold)
    case tensorType(TensorType)
    case metric(symbol: String, manifold: String)
    case connection(symbol: String, manifold: String)
    case curvature(symbol: String, manifold: String)
    case raw(String)
}

public struct ManifoldType: Hashable, Codable, Sendable {
    public var name: String
    public var dimension: TensorDimension

    public init(name: String, dimension: TensorDimension) {
        self.name = name
        self.dimension = dimension
    }
}

/// Whether a geometric tensor is attached to one fiber or is a field over the
/// manifold. A point name is a symbolic identity, not a memory address.
public enum TensorLocation: Hashable, Codable, Sendable {
    case atPoint(String)
    case field
}

public enum TensorSymmetry: String, Hashable, Codable, Sendable {
    case none
    case symmetric
    case alternating
    case metric
}

/// The coordinate-free type of a tensor on a manifold.
///
/// The variance array records slots in source order. Storage shape and layout
/// intentionally do not appear here; those belong to computational lowering.
public struct GeometricTensorType: Hashable, Codable, Sendable {
    public var scalar: ScalarDomain
    public var manifold: String
    public var dimension: TensorDimension
    public var location: TensorLocation
    public var variance: [Variance]
    public var symmetry: TensorSymmetry

    public init(
        scalar: ScalarDomain = .real(precision: .unspecified),
        manifold: String,
        dimension: TensorDimension,
        location: TensorLocation,
        variance: [Variance],
        symmetry: TensorSymmetry = .none
    ) {
        self.scalar = scalar
        self.manifold = manifold
        self.dimension = dimension
        self.location = location
        self.variance = variance
        self.symmetry = symmetry
    }

    public var rank: Int { variance.count }
    public var contravariantRank: Int {
        variance.count(where: { $0 == .contravariant })
    }
    public var covariantRank: Int {
        variance.count(where: { $0 == .covariant })
    }

    public func replacing(
        variance: [Variance],
        symmetry: TensorSymmetry = .none
    ) -> Self {
        Self(
            scalar: scalar,
            manifold: manifold,
            dimension: dimension,
            location: location,
            variance: variance,
            symmetry: symmetry
        )
    }

    public func located(at point: String) -> Self {
        var copy = self
        copy.location = .atPoint(point)
        return copy
    }
}

extension GeometricTensorType: CustomStringConvertible {
    public var description: String {
        let type = "Tensor(\(contravariantRank),\(covariantRank))"
        let locationDescription: String
        switch location {
        case .atPoint(let point): locationDescription = " at \(point) ∈ \(manifold)"
        case .field: locationDescription = " field on \(manifold)"
        }
        let refinement = symmetry == .none ? "" : " [\(symmetry.rawValue)]"
        return type + locationDescription + refinement
    }
}

public struct IndexedTensorTerm: Hashable, Codable, Sendable {
    public var symbol: String
    public var type: GeometricTensorType
    public var indices: [TensorIndex]

    public init(
        symbol: String,
        type: GeometricTensorType,
        indices: [TensorIndex]
    ) {
        self.symbol = symbol
        self.type = type
        self.indices = indices
    }
}

public enum EinsteinIndexError: Error, Hashable, Sendable {
    case rankMismatch(symbol: String, expected: Int, actual: Int)
    case varianceMismatch(symbol: String, slot: Int, expected: Variance, actual: Variance)
    case incompatibleTensorSpaces(left: String, right: String)
    case incompatibleTensorLocations
    case incompatibleIndexSpaces(index: String)
    case repeatedMoreThanTwice(index: String, count: Int)
    case cannotContractSameVariance(index: String, variance: Variance)
}

extension EinsteinIndexError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .rankMismatch(let symbol, let expected, let actual):
            return "\(symbol) has rank \(expected), but received \(actual) indices."
        case .varianceMismatch(let symbol, let slot, let expected, let actual):
            return "Index slot \(slot) of \(symbol) is \(expected.rawValue), not \(actual.rawValue)."
        case .incompatibleTensorSpaces(let left, let right):
            return "Cannot combine tensors on different manifolds: \(left) and \(right)."
        case .incompatibleTensorLocations:
            return "Cannot combine tensors belonging to different fibers."
        case .incompatibleIndexSpaces(let index):
            return "Index \(index) refers to incompatible spaces."
        case .repeatedMoreThanTwice(let index, let count):
            return "Einstein index \(index) occurs \(count) times; an index may occur at most twice."
        case .cannotContractSameVariance(let index, let variance):
            return "Index \(index) occurs twice with \(variance.rawValue) variance; contraction requires one upper and one lower occurrence."
        }
    }
}

/// Validates a product of indexed tensor terms and infers the tensor type of
/// its free indices. Repeated upper/lower pairs are contracted explicitly by
/// later lowering; the validator never turns index symbols into integers.
public struct EinsteinIndexValidator: Sendable {
    public init() {}

    public func resultType(
        of terms: [IndexedTensorTerm]
    ) throws -> GeometricTensorType? {
        guard let first = terms.first else { return nil }
        var occurrences: [ScopedIndexKey: [TensorIndex]] = [:]
        var freeOrder: [ScopedIndexKey] = []

        for term in terms {
            guard term.type.manifold == first.type.manifold else {
                throw EinsteinIndexError.incompatibleTensorSpaces(
                    left: first.type.manifold,
                    right: term.type.manifold
                )
            }
            guard term.type.location == first.type.location else {
                throw EinsteinIndexError.incompatibleTensorLocations
            }
            guard term.indices.count == term.type.rank else {
                throw EinsteinIndexError.rankMismatch(
                    symbol: term.symbol,
                    expected: term.type.rank,
                    actual: term.indices.count
                )
            }
            for (slot, index) in term.indices.enumerated() {
                let expected = term.type.variance[slot]
                guard index.variance == expected else {
                    throw EinsteinIndexError.varianceMismatch(
                        symbol: term.symbol,
                        slot: slot,
                        expected: expected,
                        actual: index.variance
                    )
                }
                if let space = index.space, space != term.type.manifold {
                    throw EinsteinIndexError.incompatibleIndexSpaces(index: index.symbol)
                }
                let key = ScopedIndexKey(index)
                if occurrences[key] == nil { freeOrder.append(key) }
                occurrences[key, default: []].append(index)
            }
        }

        for (key, values) in occurrences {
            guard values.count <= 2 else {
                throw EinsteinIndexError.repeatedMoreThanTwice(
                    index: key.symbol,
                    count: values.count
                )
            }
            if values.count == 2, values[0].variance == values[1].variance {
                throw EinsteinIndexError.cannotContractSameVariance(
                    index: key.symbol,
                    variance: values[0].variance
                )
            }
        }

        let freeVariance = freeOrder.compactMap { key -> Variance? in
            guard let values = occurrences[key], values.count == 1 else { return nil }
            return values[0].variance
        }
        return first.type.replacing(variance: freeVariance)
    }
}

private struct ScopedIndexKey: Hashable {
    var symbol: String
    var scope: String?

    init(_ index: TensorIndex) {
        symbol = index.symbol
        scope = index.scope
    }
}
