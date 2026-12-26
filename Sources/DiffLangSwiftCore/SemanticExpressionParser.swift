import Foundation

public struct SemanticExpressionParseError: Error, Hashable, Sendable {
    public var message: String

    public init(_ message: String) {
        self.message = message
    }
}

extension SemanticExpressionParseError: LocalizedError {
    public var errorDescription: String? { message }
}

/// Parses the deliberately small expression language used by executable
/// DiffLang source into the shared semantic graph.
///
/// Operator precedence is a surface-syntax concern. Once parsed, operators are
/// represented by stable ``SymbolID`` values and no backend needs to understand
/// the original spelling.
public struct SemanticExpressionParser: Sendable {
    public var bridgeConfiguration: SemanticBridgeConfiguration

    public init(bridgeConfiguration: SemanticBridgeConfiguration = .init()) {
        self.bridgeConfiguration = bridgeConfiguration
    }

    public func parse(_ source: String) throws -> SemanticNode {
        var lexer = Lexer(source: source)
        let tokens = try lexer.allTokens()
        var parser = Parser(
            tokens: tokens,
            bridgeConfiguration: bridgeConfiguration
        )
        return try parser.parse()
    }
}

private enum Token: Equatable {
    case integer(String)
    case number(Double)
    case text(String)
    case identifier(String)
    case operation(String)
    case leftParen
    case rightParen
    case comma
    case end
}

private struct Lexer {
    private let characters: [Character]
    private var index = 0

    init(source: String) {
        characters = Array(source)
    }

    mutating func allTokens() throws -> [Token] {
        var result: [Token] = []
        while true {
            let token = try nextToken()
            result.append(token)
            if token == .end { return result }
        }
    }

    private mutating func nextToken() throws -> Token {
        while index < characters.count, characters[index].isWhitespace {
            index += 1
        }
        guard index < characters.count else { return .end }

        let character = characters[index]
        if ["∇", "♭", "♯"].contains(character) {
            index += 1
            return .identifier(String(character))
        }
        if character.isNumber || character == "." {
            let start = index
            var hasDot = false
            while index < characters.count {
                let next = characters[index]
                if next == ".", !hasDot {
                    hasDot = true
                    index += 1
                } else if next.isNumber {
                    index += 1
                } else {
                    break
                }
            }
            let text = String(characters[start ..< index])
            guard let value = Double(text) else {
                throw SemanticExpressionParseError("Invalid number '\(text)'.")
            }
            return hasDot ? .number(value) : .integer(text)
        }

        if character.isLetter || character == "_" {
            let start = index
            index += 1
            while index < characters.count,
                  characters[index].isLetter || characters[index].isNumber
                    || characters[index] == "_" || characters[index] == "$"
                    || characters[index] == "♭" || characters[index] == "♯" {
                index += 1
            }
            return .identifier(String(characters[start ..< index]))
        }

        if character == "\"" {
            index += 1
            var result = ""
            while index < characters.count {
                let next = characters[index]
                index += 1
                if next == "\"" { return .text(result) }
                if next == "\\", index < characters.count {
                    let escaped = characters[index]
                    index += 1
                    switch escaped {
                    case "n": result.append("\n")
                    case "t": result.append("\t")
                    case "\"": result.append("\"")
                    case "\\": result.append("\\")
                    default: result.append(escaped)
                    }
                } else {
                    result.append(next)
                }
            }
            throw SemanticExpressionParseError("Unterminated string literal.")
        }

        index += 1
        switch character {
        case "(": return .leftParen
        case ")": return .rightParen
        case ",": return .comma
        default:
            if index < characters.count {
                let pair = String([character, characters[index]])
                if ["==", "!=", "<=", ">=", "&&", "||"].contains(pair) {
                    index += 1
                    return .operation(pair)
                }
            }
            if ["+", "-", "*", "/", "%", "^", "!", "<", ">", "⊗"].contains(character) {
                return .operation(String(character))
            }
            throw SemanticExpressionParseError(
                "Unexpected character '\(character)' in expression."
            )
        }
    }
}

private struct Parser {
    private let tokens: [Token]
    private let bridgeConfiguration: SemanticBridgeConfiguration
    private var index = 0

    init(tokens: [Token], bridgeConfiguration: SemanticBridgeConfiguration) {
        self.tokens = tokens
        self.bridgeConfiguration = bridgeConfiguration
    }

    mutating func parse() throws -> SemanticNode {
        let expression = try parseOr()
        guard current == .end else {
            throw SemanticExpressionParseError("Unexpected token after expression.")
        }
        return expression
    }

    private var current: Token {
        index < tokens.count ? tokens[index] : .end
    }

    private mutating func advance() {
        if index < tokens.count { index += 1 }
    }

    private mutating func take(_ operation: String) -> Bool {
        guard current == .operation(operation) else { return false }
        advance()
        return true
    }

    private mutating func parseOr() throws -> SemanticNode {
        var expression = try parseAnd()
        while take("||") {
            expression = .application(SemanticSymbols.logicOr, expression, try parseAnd())
        }
        return expression
    }

    private mutating func parseAnd() throws -> SemanticNode {
        var expression = try parseEquality()
        while take("&&") {
            expression = .application(SemanticSymbols.logicAnd, expression, try parseEquality())
        }
        return expression
    }

    private mutating func parseEquality() throws -> SemanticNode {
        var expression = try parseComparison()
        while true {
            if take("==") {
                expression = .application(
                    SemanticSymbols.relationEqual,
                    expression,
                    try parseComparison()
                )
            } else if take("!=") {
                expression = .application(
                    SemanticSymbols.relationNotEqual,
                    expression,
                    try parseComparison()
                )
            } else {
                return expression
            }
        }
    }

    private mutating func parseComparison() throws -> SemanticNode {
        var expression = try parseTerm()
        while true {
            let symbol: SymbolID?
            if take("<=") { symbol = SemanticSymbols.relationLessEqual }
            else if take(">=") { symbol = SemanticSymbols.relationGreaterEqual }
            else if take("<") { symbol = SemanticSymbols.relationLess }
            else if take(">") { symbol = SemanticSymbols.relationGreater }
            else { symbol = nil }
            guard let symbol else { return expression }
            expression = .application(symbol, expression, try parseTerm())
        }
    }

    private mutating func parseTerm() throws -> SemanticNode {
        var expression = try parseFactor()
        while true {
            if take("+") {
                expression = .application(
                    SemanticSymbols.arithmeticAdd,
                    expression,
                    try parseFactor()
                )
            } else if take("-") {
                expression = .application(
                    SemanticSymbols.arithmeticSubtract,
                    expression,
                    try parseFactor()
                )
            } else {
                return expression
            }
        }
    }

    private mutating func parseFactor() throws -> SemanticNode {
        var expression = try parsePower()
        while true {
            if take("*") {
                expression = .application(
                    SemanticSymbols.arithmeticMultiply,
                    expression,
                    try parsePower()
                )
            } else if take("/") {
                expression = .application(
                    SemanticSymbols.arithmeticDivide,
                    expression,
                    try parsePower()
                )
            } else if take("%") {
                expression = .application(
                    SemanticSymbols.arithmeticRemainder,
                    expression,
                    try parsePower()
                )
            } else if take("⊗") {
                expression = .application(
                    SemanticSymbols.geometryTensorProduct,
                    expression,
                    try parsePower()
                )
            } else {
                return expression
            }
        }
    }

    private mutating func parsePower() throws -> SemanticNode {
        var expression = try parseUnary()
        if take("^") {
            expression = .application(
                SemanticSymbols.arithmeticPower,
                expression,
                try parsePower()
            )
        }
        return expression
    }

    private mutating func parseUnary() throws -> SemanticNode {
        if take("+") { return try parseUnary() }
        if take("-") {
            return .application(SemanticSymbols.arithmeticNegate, try parseUnary())
        }
        if take("!") {
            return .application(SemanticSymbols.logicNot, try parseUnary())
        }
        return try parsePrimary()
    }

    private mutating func parsePrimary() throws -> SemanticNode {
        switch current {
        case .integer(let value):
            advance()
            return .literal(.integer(value))
        case .number(let value):
            advance()
            return .real(value)
        case .text(let value):
            advance()
            return .string(value)
        case .identifier(let name):
            advance()
            if name.caseInsensitiveCompare("true") == .orderedSame {
                return .literal(.boolean(true))
            }
            if name.caseInsensitiveCompare("false") == .orderedSame {
                return .literal(.boolean(false))
            }
            guard current == .leftParen else { return .variable(name) }
            advance()
            var arguments: [SemanticNode] = []
            if current != .rightParen {
                while true {
                    arguments.append(try parseOr())
                    if current == .comma {
                        advance()
                        continue
                    }
                    break
                }
            }
            guard current == .rightParen else {
                throw SemanticExpressionParseError(
                    "Expected ')' after arguments to '\(name)'."
                )
            }
            advance()
            return .application(
                operator: bridgeConfiguration.symbol(forCall: name),
                arguments: arguments
            )
        case .leftParen:
            advance()
            let expression = try parseOr()
            guard current == .rightParen else {
                throw SemanticExpressionParseError("Expected ')' after expression.")
            }
            advance()
            return expression
        default:
            throw SemanticExpressionParseError("Expected a value or expression.")
        }
    }
}
