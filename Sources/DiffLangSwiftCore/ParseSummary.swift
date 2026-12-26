import Foundation

public struct ParseSummary: Sendable {
    public private(set) var modules: Int = 0
    public private(set) var statements: Int = 0
    public private(set) var calls: Int = 0

    public private(set) var moduleNames: Set<String> = []
    public private(set) var callNames: Set<String> = []
    public private(set) var variableNames: Set<String> = []

    public init() {}

    public mutating func incrementModules() {
        modules += 1
    }

    public mutating func incrementStatements() {
        statements += 1
    }

    public mutating func incrementCalls() {
        calls += 1
    }

    public mutating func addModuleName(_ name: String) {
        moduleNames.insert(name)
    }

    public mutating func addCallName(_ name: String) {
        callNames.insert(name)
    }

    public mutating func addVariableName(_ name: String) {
        variableNames.insert(name)
    }
}
