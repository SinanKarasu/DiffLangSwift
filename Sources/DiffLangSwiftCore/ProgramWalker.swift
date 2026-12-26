import Foundation

public protocol ProgramListener: AnyObject {
    func enterModule(_ module: ModuleDecl)
    func enterStatement(_ statement: Statement)
    func enterCall(name: String)
}

public extension ProgramListener {
    func enterModule(_ module: ModuleDecl) {}
    func enterStatement(_ statement: Statement) {}
    func enterCall(name: String) {}
}

public enum ProgramWalker {
    public static func walk(_ program: ProgramUnit, listeners: [ProgramListener]) {
        for module in program.modules {
            listeners.forEach { $0.enterModule(module) }
            for statement in module.body {
                walk(statement, listeners: listeners)
            }
        }
    }

    private static func walk(_ statement: Statement, listeners: [ProgramListener]) {
        listeners.forEach { $0.enterStatement(statement) }

        switch statement {
        case .call(let name, _):
            listeners.forEach { $0.enterCall(name: name) }

        case .ifThen(_, let thenBody, let elseBody):
            thenBody.forEach { walk($0, listeners: listeners) }
            elseBody.forEach { walk($0, listeners: listeners) }

        case .forLoop(_, _, _, _, let body):
            body.forEach { walk($0, listeners: listeners) }

        case .binding, .assignment, .print, .raw:
            break
        }
    }
}
