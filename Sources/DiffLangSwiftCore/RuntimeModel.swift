import Foundation

public enum DiffLangRuntimeCapability: String, Hashable, Codable, Sendable {
    case scalarArithmetic
    case functions
    case controlFlow
    case tensorValues
    case tensorContraction
    case numericalDifferentiation
    case cooperativeCancellation
}

public struct DiffLangRuntimeDescriptor: Hashable, Codable, Sendable {
    public var id: String
    public var displayName: String
    public var capabilities: Set<DiffLangRuntimeCapability>

    public init(
        id: String,
        displayName: String,
        capabilities: Set<DiffLangRuntimeCapability>
    ) {
        self.id = id
        self.displayName = displayName
        self.capabilities = capabilities
    }
}

public struct DiffLangTensorValue: Hashable, Codable, Sendable {
    public var shape: [Int]
    public var elements: [Double]

    public init(shape: [Int], elements: [Double]) throws {
        guard shape.allSatisfy({ $0 >= 0 }) else {
            throw DiffLangRuntimeError("Tensor dimensions cannot be negative.")
        }
        let expectedCount = try shape.reduce(1) { partialResult, dimension in
            let (product, overflow) = partialResult.multipliedReportingOverflow(
                by: dimension
            )
            guard !overflow else {
                throw DiffLangRuntimeError("Tensor shape is too large.")
            }
            return product
        }
        guard expectedCount == elements.count else {
            throw DiffLangRuntimeError(
                "Tensor shape \(shape) requires \(expectedCount) elements; received \(elements.count)."
            )
        }
        self.shape = shape
        self.elements = elements
    }
}

extension DiffLangTensorValue: CustomStringConvertible {
    public var description: String {
        let values = elements.map { value in
            value.isFinite && value.rounded() == value
                ? String(format: "%.0f", value)
                : String(value)
        }
        return "Tensor(shape: \(shape), values: [\(values.joined(separator: ", "))])"
    }
}

public indirect enum DiffLangValue: Hashable, Codable, Sendable {
    case boolean(Bool)
    case integer(String)
    case real(Double)
    case string(String)
    case tensor(DiffLangTensorValue)
    case tuple([DiffLangValue])
    case void
}

extension DiffLangValue: CustomStringConvertible {
    public var description: String {
        switch self {
        case .boolean(let value):
            return value ? "true" : "false"
        case .integer(let value):
            return value
        case .real(let value):
            if value.isFinite, value.rounded() == value {
                return String(format: "%.0f", value)
            }
            return String(value)
        case .string(let value):
            return value
        case .tensor(let tensor):
            return tensor.description
        case .tuple(let values):
            return "(\(values.map(\.description).joined(separator: ", ")))"
        case .void:
            return "void"
        }
    }
}

public enum DiffLangExecutionStatus: String, Hashable, Codable, Sendable {
    case completed
    case stopped
    case failed
}

public enum DiffLangExecutionEventKind: String, Hashable, Codable, Sendable {
    case runStarted
    case moduleEntered
    case statementWillExecute
    case variableChanged
    case output
    case moduleExited
    case runFinished
    case runStopped
    case failure
}

public struct DiffLangExecutionEvent: Hashable, Codable, Sendable {
    public var id: Int
    public var kind: DiffLangExecutionEventKind
    public var message: String
    public var source: SourceLocation
    public var module: String?

    public init(
        id: Int,
        kind: DiffLangExecutionEventKind,
        message: String,
        source: SourceLocation = .unknown,
        module: String? = nil
    ) {
        self.id = id
        self.kind = kind
        self.message = message
        self.source = source
        self.module = module
    }
}

public struct DiffLangExecutionDiagnostic: Hashable, Codable, Sendable {
    public var message: String
    public var source: SourceLocation

    public init(message: String, source: SourceLocation = .unknown) {
        self.message = message
        self.source = source
    }
}

public struct DiffLangExecutionResult: Hashable, Codable, Sendable {
    public var status: DiffLangExecutionStatus
    public var output: [String]
    public var diagnostics: [DiffLangExecutionDiagnostic]
    public var events: [DiffLangExecutionEvent]
    public var variables: [String: DiffLangValue]

    public init(
        status: DiffLangExecutionStatus,
        output: [String] = [],
        diagnostics: [DiffLangExecutionDiagnostic] = [],
        events: [DiffLangExecutionEvent] = [],
        variables: [String: DiffLangValue] = [:]
    ) {
        self.status = status
        self.output = output
        self.diagnostics = diagnostics
        self.events = events
        self.variables = variables
    }

    public var transcript: String {
        output.isEmpty ? "" : output.joined(separator: "\n") + "\n"
    }
}

public struct DiffLangRuntimeError: Error, Hashable, Sendable {
    public var message: String
    public var source: SourceLocation

    public init(_ message: String, source: SourceLocation = .unknown) {
        self.message = message
        self.source = source
    }
}

extension DiffLangRuntimeError: LocalizedError {
    public var errorDescription: String? {
        source.line > 0 ? "Line \(source.line): \(message)" : message
    }
}
