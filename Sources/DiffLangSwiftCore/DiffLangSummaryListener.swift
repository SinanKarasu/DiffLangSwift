import Foundation

public final class DiffLangSummaryListener: ProgramListener {
    public private(set) var summary: ParseSummary

    public init(summary: ParseSummary = ParseSummary()) {
        self.summary = summary
    }

    public func enterModule(_ module: ModuleDecl) {
        summary.incrementModules()
        summary.addModuleName(module.name)
    }

    public func enterStatement(_ statement: Statement) {
        summary.incrementStatements()
        if case .call(let name, _) = statement {
            summary.incrementCalls()
            summary.addCallName(name)
        }
    }

    public func enterCall(name: String) {
        summary.addCallName(name)
    }
}
