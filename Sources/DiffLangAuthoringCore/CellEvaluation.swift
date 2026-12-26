import Foundation

public struct CellEvaluationRequest: Hashable, Codable, Sendable {
    public var blockID: String
    public var language: String
    public var source: String

    public init(blockID: String, language: String, source: String) {
        self.blockID = blockID
        self.language = language.lowercased()
        self.source = source
    }
}

public struct CellEvaluationResult: Hashable, Codable, Sendable {
    public var textualOutput: String
    public var mimeType: String

    public init(
        textualOutput: String,
        mimeType: String = "text/plain"
    ) {
        self.textualOutput = textualOutput
        self.mimeType = mimeType
    }
}

public protocol CellEvaluator: Sendable {
    var language: String { get }

    func evaluate(
        _ request: CellEvaluationRequest
    ) async throws -> CellEvaluationResult
}

public struct CellEvaluatorRegistry: Sendable {
    private var evaluators: [String: any CellEvaluator]

    public init(evaluators: [any CellEvaluator] = []) {
        self.evaluators = Dictionary(
            uniqueKeysWithValues: evaluators.map {
                ($0.language.lowercased(), $0)
            }
        )
    }

    public mutating func register(_ evaluator: any CellEvaluator) {
        evaluators[evaluator.language.lowercased()] = evaluator
    }

    public func evaluator(for language: String) -> (any CellEvaluator)? {
        evaluators[language.lowercased()]
    }
}
