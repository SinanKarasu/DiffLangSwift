import Foundation

public final class DiffLangSymbolVisitor {
    public private(set) var variableNames: Set<String> = []
    public private(set) var callNames: Set<String> = []

    public init() {}

    public func visit(_ program: ProgramUnit) {
        for module in program.modules {
            for parameter in module.parameters {
                variableNames.insert(parameter)
            }
            module.body.forEach(visit)
        }
    }

    private func visit(_ statement: Statement) {
        switch statement {
        case .binding(let name, _, let value):
            variableNames.insert(name)
            visit(value)

        case .assignment(let target, _, let value):
            variableNames.insert(target)
            visit(value)

        case .print(let items):
            items.forEach(visit)

        case .call(let name, let args):
            callNames.insert(name)
            args.forEach(visit)

        case .ifThen(let condition, let thenBody, let elseBody):
            visit(condition)
            thenBody.forEach(visit)
            elseBody.forEach(visit)

        case .forLoop(let variable, let start, let end, let step, let body):
            variableNames.insert(variable)
            visit(start)
            visit(end)
            if let step {
                visit(step)
            }
            body.forEach(visit)

        case .raw:
            break
        }
    }

    private func visit(_ expression: Expression) {
        switch expression {
        case .identifier(let name):
            variableNames.insert(name)

        case .call(let name, let args):
            callNames.insert(name)
            args.forEach(visit)

        case .tensorLiteral(let tensor):
            variableNames.insert(tensor.symbol)
            tensor.indices.forEach { variableNames.insert($0.symbol) }

        case .stringLiteral, .numberLiteral, .booleanLiteral, .raw:
            break
        }
    }
}
