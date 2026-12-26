import Foundation

public struct LegacyExecutionVisitor {
    private let hooks: ExecutionHooks

    public init(hooks: ExecutionHooks) {
        self.hooks = hooks
    }

    public func visit(_ program: ProgramUnit) {
        for module in program.modules {
            for statement in module.body {
                visit(statement)
            }
        }
    }

    private func visit(_ statement: Statement) {
        switch statement {
        case .binding(let name, let mutability, let value):
            hooks.onAssignment(
                target: "\(mutability.sourceKeyword) \(name)",
                op: "=",
                value: render(value)
            )

        case .assignment(let target, let op, let value):
            hooks.onAssignment(target: target, op: op, value: render(value))

        case .print(let items):
            hooks.onPrint(renderedArgs: items.map(render).joined(separator: ", "))

        case .call(let name, let args):
            hooks.onCall(callee: name, renderedArgs: args.map(render).joined(separator: ", "))

        case .ifThen(let condition, let thenBody, let elseBody):
            hooks.onBranch(kind: "if", expressionText: render(condition))
            thenBody.forEach(visit)
            elseBody.forEach(visit)

        case .forLoop(let variable, let start, let end, let step, let body):
            let stepText = step.map(render) ?? "1"
            hooks.onLoop(kind: "for", headerText: "\(variable)=\(render(start))..\(render(end)) step \(stepText)")
            body.forEach(visit)

        case .raw:
            break
        }
    }

    private func render(_ expression: Expression) -> String {
        switch expression {
        case .identifier(let name):
            return name
        case .stringLiteral(let value):
            return "\"\(value)\""
        case .numberLiteral(let value):
            return String(value)
        case .booleanLiteral(let value):
            return String(value)
        case .call(let name, let args):
            return "\(name)(\(args.map(render).joined(separator: ", ")) )"
        case .tensorLiteral(let tensor):
            let idx = tensor.indices.map { "\($0.symbol):\($0.variance.rawValue)" }.joined(separator: ",")
            return "\(tensor.symbol){\(idx)}"
        case .raw(let text):
            return text
        }
    }
}
