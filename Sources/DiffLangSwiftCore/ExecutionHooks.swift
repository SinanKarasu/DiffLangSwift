import Foundation

public protocol ExecutionHooks {
    func onAssignment(target: String, op: String, value: String)
    func onPrint(renderedArgs: String)
    func onCall(callee: String, renderedArgs: String)
    func onBranch(kind: String, expressionText: String)
    func onLoop(kind: String, headerText: String)
}

public extension ExecutionHooks {
    func onAssignment(target: String, op: String, value: String) {}
    func onPrint(renderedArgs: String) {}
    func onCall(callee: String, renderedArgs: String) {}
    func onBranch(kind: String, expressionText: String) {}
    func onLoop(kind: String, headerText: String) {}
}
