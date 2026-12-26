import Foundation

public struct SourceLocation: Hashable, Codable, Sendable {
    public let line: Int
    public let column: Int

    public init(line: Int, column: Int) {
        self.line = line
        self.column = column
    }

    public static let unknown = SourceLocation(line: 0, column: 0)
}

public enum ModuleKind: String, Hashable, Codable, Sendable {
    case program
    case subroutine
    case function
    case unknown
}

public struct ProgramUnit: Sendable {
    public var modules: [ModuleDecl]
    public var sourcePath: String?

    public init(modules: [ModuleDecl], sourcePath: String? = nil) {
        self.modules = modules
        self.sourcePath = sourcePath
    }
}

public struct ModuleDecl: Sendable {
    public var kind: ModuleKind
    public var name: String
    public var parameters: [String]
    public var body: [Statement]
    /// One source location per top-level body statement. Keeping source maps
    /// beside the provisional AST preserves its existing enum shape while
    /// giving runtimes and debuggers stable lines to observe.
    public var statementLocations: [SourceLocation]
    public var location: SourceLocation

    public init(
        kind: ModuleKind,
        name: String,
        parameters: [String],
        body: [Statement] = [],
        statementLocations: [SourceLocation] = [],
        location: SourceLocation = .unknown
    ) {
        self.kind = kind
        self.name = name
        self.parameters = parameters
        self.body = body
        self.statementLocations = statementLocations
        self.location = location
    }
}

public enum Expression: Sendable {
    case identifier(String)
    case stringLiteral(String)
    case numberLiteral(Double)
    case booleanLiteral(Bool)
    case call(name: String, args: [Expression])
    case tensorLiteral(TensorLiteral)
    case raw(String)
}

public enum DiffLangBindingMutability: String, Hashable, Codable, Sendable {
    case immutable
    case mutable

    public var sourceKeyword: String {
        switch self {
        case .immutable: "let"
        case .mutable: "var"
        }
    }
}

public enum Statement: Sendable {
    case binding(
        name: String,
        mutability: DiffLangBindingMutability,
        value: Expression
    )
    case assignment(target: String, op: String, value: Expression)
    case print(items: [Expression])
    case call(name: String, args: [Expression])
    case ifThen(condition: Expression, thenBody: [Statement], elseBody: [Statement])
    case forLoop(variable: String, start: Expression, end: Expression, step: Expression?, body: [Statement])
    case raw(String)
}
