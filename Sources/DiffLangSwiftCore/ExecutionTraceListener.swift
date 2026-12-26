import Foundation

public final class ExecutionTraceListener: ProgramListener {
    private var lines: [String] = []

    public init() {}

    public func enterModule(_ module: ModuleDecl) {
        lines.append("ENTER MODULE \(module.kind.rawValue) \(module.name)")
    }

    public func enterStatement(_ statement: Statement) {
        lines.append("STATEMENT \(render(statement))")
    }

    public func enterCall(name: String) {
        lines.append("CALL \(name)")
    }

    public func tracePreview(maxLines: Int = 5) -> [String] {
        Array(lines.prefix(maxLines))
    }

    private func render(_ statement: Statement) -> String {
        switch statement {
        case .binding(let name, let mutability, _):
            return "\(mutability.sourceKeyword) \(name) = ..."
        case .assignment(let target, let op, _):
            return "\(target) \(op) ..."
        case .print:
            return "print ..."
        case .call(let name, _):
            return "call \(name)"
        case .ifThen:
            return "if ..."
        case .forLoop(let variable, _, _, _, _):
            return "for \(variable) ..."
        case .raw(let raw):
            return raw
        }
    }
}
