import ANTLRLanguageCore
import Foundation
@preconcurrency import Antlr4

/// An editor-native source range attached to a semantic occurrence.
///
/// ANTLR reports Unicode-scalar offsets while AppKit and UIKit selections use
/// UTF-16. Keeping both here prevents every editor client from repeating the
/// conversion and, importantly, gives diagnostics a range rather than only a
/// source line.
public struct SemanticSourceSpan: Hashable, Codable, Sendable {
    public var start: SourceLocation
    public var end: SourceLocation
    public var scalarOffset: Int
    public var scalarLength: Int
    public var utf16Location: Int
    public var utf16Length: Int

    public init(
        start: SourceLocation,
        end: SourceLocation,
        scalarOffset: Int,
        scalarLength: Int,
        utf16Location: Int,
        utf16Length: Int
    ) {
        self.start = start
        self.end = end
        self.scalarOffset = scalarOffset
        self.scalarLength = scalarLength
        self.utf16Location = utf16Location
        self.utf16Length = utf16Length
    }

    public var utf16Range: NSRange {
        NSRange(location: utf16Location, length: utf16Length)
    }

    fileprivate func union(_ other: Self) -> Self {
        let scalarStart = min(scalarOffset, other.scalarOffset)
        let scalarEnd = max(
            scalarOffset + scalarLength,
            other.scalarOffset + other.scalarLength
        )
        let utf16Start = min(utf16Location, other.utf16Location)
        let utf16End = max(
            utf16Location + utf16Length,
            other.utf16Location + other.utf16Length
        )
        let beginsWithSelf = scalarOffset <= other.scalarOffset
        return Self(
            start: beginsWithSelf ? start : other.start,
            end: beginsWithSelf ? other.end : end,
            scalarOffset: scalarStart,
            scalarLength: scalarEnd - scalarStart,
            utf16Location: utf16Start,
            utf16Length: utf16End - utf16Start
        )
    }
}

/// A path through a semantic tree, rooted at `[]`.
///
/// Components index `application` arguments. For an `attributed` node, component
/// 0 is the value and component `1 + i` is attribute `i`.
///
/// Paths identify occurrences rather than values. Two identical `x` nodes in
/// `x / x` therefore retain two different source locations.
public struct SemanticNodePath: Hashable, Codable, Sendable {
    public var components: [Int]

    public init(_ components: [Int] = []) {
        self.components = components
    }

    public static let root = Self()

    public func appending(_ component: Int) -> Self {
        Self(components + [component])
    }

    fileprivate func prefixed(by component: Int) -> Self {
        Self([component] + components)
    }
}

public struct SemanticSourceMap: Hashable, Codable, Sendable {
    public struct Entry: Hashable, Codable, Sendable {
        public var path: SemanticNodePath
        public var span: SemanticSourceSpan

        public init(path: SemanticNodePath, span: SemanticSourceSpan) {
            self.path = path
            self.span = span
        }
    }

    public var entries: [Entry]

    public init(entries: [Entry] = []) {
        self.entries = entries
    }

    public func span(at path: SemanticNodePath) -> SemanticSourceSpan? {
        entries.first { $0.path == path }?.span
    }

    /// The entries for the subexpression at `path`, relative to it.
    public func subtree(at path: SemanticNodePath) -> SemanticSourceMap {
        let prefix = path.components
        return SemanticSourceMap(entries: entries.filter { $0.path.components.starts(with: prefix) }.map {
            Entry(path: SemanticNodePath(Array($0.path.components.dropFirst(prefix.count))), span: $0.span)
        })
    }

    /// The span at `path`, or that of its closest recorded ancestor.
    public func nearestSpan(at path: SemanticNodePath) -> SemanticSourceSpan? {
        var path = path
        while true {
            if let span = span(at: path) { return span }
            guard !path.components.isEmpty else { return nil }
            path.components.removeLast()
        }
    }
}

public struct LoweredSemanticExpression: Hashable, Codable, Sendable {
    public var source: String
    public var expression: SemanticNode
    public var sourceMap: SemanticSourceMap

    public init(
        source: String,
        expression: SemanticNode,
        sourceMap: SemanticSourceMap
    ) {
        self.source = source
        self.expression = expression
        self.sourceMap = sourceMap
    }
}

public enum ANTLRSemanticLoweringError: Error, Hashable, Sendable {
    case syntax(DiffLangSyntaxAssessment)
    case malformedParseTree(String)
    case unsupportedConstruct(String, SemanticSourceSpan?)
    case invalidLiteral(String, SemanticSourceSpan?)
}

extension ANTLRSemanticLoweringError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .syntax(let assessment):
            let details = assessment.diagnostics.map(\.message).joined(separator: "; ")
            return details.isEmpty ? "The expression is not complete." : details
        case .malformedParseTree(let message):
            return "ANTLR produced an unusable expression tree: \(message)"
        case .unsupportedConstruct(let construct, _):
            return "Semantic lowering does not yet support \(construct)."
        case .invalidLiteral(let literal, _):
            return "The literal '\(literal)' cannot be represented semantically."
        }
    }
}

/// Lowers the generated ANTLR expression tree into DiffLang's stable semantic
/// graph and records the source span of every semantic occurrence.
///
/// This is intentionally separate from syntax assessment: ANTLR owns surface
/// precedence and recovery; semantic passes consume only `SemanticNode`.
public struct DiffLangANTLRSemanticLowerer: Sendable {
    public var bridgeConfiguration: SemanticBridgeConfiguration

    public init(bridgeConfiguration: SemanticBridgeConfiguration = .init()) {
        self.bridgeConfiguration = bridgeConfiguration
    }

    public func lowerExpression(_ source: String) throws -> LoweredSemanticExpression {
        let assessment = DiffLangSyntaxService().assess(source, as: .expression)
        guard assessment.disposition == .complete else {
            throw ANTLRSemanticLoweringError.syntax(assessment)
        }

        let lowered = try ANTLRRuntimeAccess.withLock {
            let lexer = DiffLangLexer(ANTLRInputStream(source))
            lexer.removeErrorListeners()
            let tokenStream = CommonTokenStream(lexer)
            let parser = try DiffLangParser(tokenStream)
            parser.removeErrorListeners()
            let root = try parser.expressionUnit()
            guard parser.getNumberOfSyntaxErrors() == 0,
                  let expression = root.expression() else {
                throw ANTLRSemanticLoweringError.malformedParseTree(
                    "the expression entry rule did not contain an expression"
                )
            }
            return try Builder(
                source: source,
                bridgeConfiguration: bridgeConfiguration
            ).lower(expression)
        }

        return LoweredSemanticExpression(
            source: source,
            expression: lowered.node,
            sourceMap: SemanticSourceMap(entries: lowered.entries)
        )
    }
}

/// A lowered occurrence with the source spans of its whole subtree.
struct LoweredNode {
    var node: SemanticNode
    var span: SemanticSourceSpan
    var entries: [SemanticSourceMap.Entry]

    func respanned(_ newSpan: SemanticSourceSpan) -> Self {
        var copy = self
        copy.span = newSpan
        if let rootIndex = copy.entries.firstIndex(where: { $0.path == .root }) {
            copy.entries[rootIndex].span = newSpan
        } else {
            copy.entries.insert(.init(path: .root, span: newSpan), at: 0)
        }
        return copy
    }

    var sourceMap: SemanticSourceMap { SemanticSourceMap(entries: entries) }

    static func leaf(_ node: SemanticNode, span: SemanticSourceSpan) -> Self {
        Self(node: node, span: span, entries: [.init(path: .root, span: span)])
    }

    static func application(
        _ symbol: SymbolID,
        _ arguments: [Self],
        span: SemanticSourceSpan
    ) -> Self {
        var entries = [SemanticSourceMap.Entry(path: .root, span: span)]
        for (index, argument) in arguments.enumerated() {
            entries.append(contentsOf: argument.prefixedEntries(by: index))
        }
        return Self(
            node: .application(operator: symbol, arguments: arguments.map(\.node)),
            span: span,
            entries: entries
        )
    }

    func attributed(_ attributes: [(key: SymbolID, value: Self)]) -> Self {
        var entries = [SemanticSourceMap.Entry(path: .root, span: span)]
        entries.append(contentsOf: prefixedEntries(by: 0))
        for (index, attribute) in attributes.enumerated() {
            entries.append(contentsOf: attribute.value.prefixedEntries(by: index + 1))
        }
        return Self(
            node: .attributed(node, attributes: attributes.map {
                SemanticAttribute(key: $0.key, value: $0.value.node)
            }),
            span: span,
            entries: entries
        )
    }

    private func prefixedEntries(by component: Int) -> [SemanticSourceMap.Entry] {
        entries.map { .init(path: $0.path.prefixed(by: component), span: $0.span) }
    }
}

private struct Builder {
    let source: String
    let bridgeConfiguration: SemanticBridgeConfiguration

    func lower(_ context: ParserRuleContext) throws -> LoweredNode {
        switch context.getRuleIndex() {
        case DiffLangParser.RULE_expression,
             DiffLangParser.RULE_logicalOrExpression,
             DiffLangParser.RULE_logicalXorExpression,
             DiffLangParser.RULE_logicalAndExpression,
             DiffLangParser.RULE_bitwiseOrExpression,
             DiffLangParser.RULE_bitwiseXorExpression,
             DiffLangParser.RULE_bitwiseAndExpression,
             DiffLangParser.RULE_equalityExpression,
             DiffLangParser.RULE_relationalExpression,
             DiffLangParser.RULE_shiftExpression,
             DiffLangParser.RULE_additiveExpression,
             DiffLangParser.RULE_multiplicativeExpression:
            return try lowerFold(context)

        case DiffLangParser.RULE_powerExpression:
            return try lowerPower(context)

        case DiffLangParser.RULE_unaryExpression:
            return try lowerUnary(context)

        case DiffLangParser.RULE_primaryExpression:
            return try lowerPrimary(context)

        case DiffLangParser.RULE_literal:
            return try lowerLiteral(context)

        case DiffLangParser.RULE_variableReference,
             DiffLangParser.RULE_identifier,
             DiffLangParser.RULE_callableName:
            return leaf(.variable(compactText(context)), in: context)

        case DiffLangParser.RULE_argument,
             DiffLangParser.RULE_valueArrayExpression:
            return try lowerOnlyChild(context)

        case DiffLangParser.RULE_valueArray:
            let values = try childContexts(context)
                .filter { $0.getRuleIndex() == DiffLangParser.RULE_valueArrayExpression }
                .map(lower)
            return application(SemanticSymbols.list, values, span: span(of: context))

        default:
            throw ANTLRSemanticLoweringError.unsupportedConstruct(
                ruleName(context.getRuleIndex()),
                span(of: context)
            )
        }
    }

    private func lowerFold(_ context: ParserRuleContext) throws -> LoweredNode {
        let parts = context.children ?? []
        var current: LoweredNode?
        var pendingOperator: SymbolID?

        for part in parts {
            if let terminal = part as? TerminalNode,
               let token = terminal.getSymbol(),
               token.getType() != Lexer.EOF {
                pendingOperator = try symbol(for: token, span: span(of: context))
                continue
            }
            guard let child = part as? ParserRuleContext else { continue }
            let next = try lower(child)
            guard let existing = current else {
                current = next
                continue
            }
            guard let operatorSymbol = pendingOperator else {
                throw ANTLRSemanticLoweringError.malformedParseTree(
                    "two operands appeared without an operator"
                )
            }
            current = application(
                operatorSymbol,
                [existing, next],
                span: existing.span.union(next.span)
            )
            pendingOperator = nil
        }

        guard let current else {
            throw ANTLRSemanticLoweringError.malformedParseTree(
                "\(ruleName(context.getRuleIndex())) had no operand"
            )
        }
        return current.respanned(span(of: context))
    }

    private func lowerPower(_ context: ParserRuleContext) throws -> LoweredNode {
        let operands = childContexts(context)
        guard let baseContext = operands.first else {
            throw ANTLRSemanticLoweringError.malformedParseTree("power had no base")
        }
        let base = try lower(baseContext)
        guard operands.count > 1 else {
            return base.respanned(span(of: context))
        }
        let exponent = try lower(operands[1])
        return application(
            SemanticSymbols.arithmeticPower,
            [base, exponent],
            span: span(of: context)
        )
    }

    private func lowerUnary(_ context: ParserRuleContext) throws -> LoweredNode {
        let children = childContexts(context)
        guard let operandContext = children.last else {
            throw ANTLRSemanticLoweringError.malformedParseTree("unary expression had no operand")
        }
        let operand = try lower(operandContext)
        guard let token = directTokens(context).first else {
            return operand.respanned(span(of: context))
        }

        switch token.getType() {
        case DiffLangLexer.PLUS:
            return operand.respanned(span(of: context))
        case DiffLangLexer.MINUS:
            return application(
                SemanticSymbols.arithmeticNegate,
                [operand],
                span: span(of: context)
            )
        case DiffLangLexer.BANG:
            return application(SemanticSymbols.logicNot, [operand], span: span(of: context))
        case DiffLangLexer.INC:
            return application(
                SemanticSymbols.arithmeticIncrement,
                [operand],
                span: span(of: context)
            )
        case DiffLangLexer.DEC:
            return application(
                SemanticSymbols.arithmeticDecrement,
                [operand],
                span: span(of: context)
            )
        default:
            throw ANTLRSemanticLoweringError.unsupportedConstruct(
                token.getText() ?? "unary operator",
                span(of: context)
            )
        }
    }

    private func lowerPrimary(_ context: ParserRuleContext) throws -> LoweredNode {
        let children = childContexts(context)
        guard let first = children.first else {
            throw ANTLRSemanticLoweringError.malformedParseTree(
                "primary expression had no value"
            )
        }

        switch first.getRuleIndex() {
        case DiffLangParser.RULE_literal:
            return try lower(first).respanned(span(of: context))

        case DiffLangParser.RULE_variableReference:
            let variable = leaf(.variable(compactText(first)), in: first)
            guard let indices = children.first(where: {
                $0.getRuleIndex() == DiffLangParser.RULE_arrayIndices
            }) else {
                return variable.respanned(span(of: context))
            }
            let loweredIndices = try childContexts(indices)
                .filter { $0.getRuleIndex() == DiffLangParser.RULE_expression }
                .map(lower)
            return application(
                SemanticSymbols.collectionIndex,
                [variable] + loweredIndices,
                span: span(of: context)
            )

        case DiffLangParser.RULE_callableName:
            let name = compactText(first)
            let arguments = try children
                .first(where: { $0.getRuleIndex() == DiffLangParser.RULE_argumentList })
                .map { list in
                    try childContexts(list)
                        .filter { $0.getRuleIndex() == DiffLangParser.RULE_argument }
                        .map(lower)
                } ?? []
            return application(
                bridgeConfiguration.symbol(forCall: name),
                arguments,
                span: span(of: context)
            )

        case DiffLangParser.RULE_valueArray:
            return try lower(first).respanned(span(of: context))

        case DiffLangParser.RULE_expression:
            let expressions = try children
                .filter { $0.getRuleIndex() == DiffLangParser.RULE_expression }
                .map(lower)
            if directTokens(context).contains(where: {
                $0.getType() == DiffLangLexer.BAR_HASH
            }) {
                return application(
                    SemanticSymbols.delimitedTensorLiteral,
                    expressions,
                    span: span(of: context)
                )
            }
            guard let expression = expressions.first else {
                throw ANTLRSemanticLoweringError.malformedParseTree(
                    "parenthesized expression had no body"
                )
            }
            return expression.respanned(span(of: context))

        default:
            throw ANTLRSemanticLoweringError.unsupportedConstruct(
                ruleName(first.getRuleIndex()),
                span(of: context)
            )
        }
    }

    private func lowerLiteral(_ context: ParserRuleContext) throws -> LoweredNode {
        guard let token = directTokens(context).first,
              let text = token.getText() else {
            throw ANTLRSemanticLoweringError.malformedParseTree("literal had no token")
        }
        let node: SemanticNode
        switch token.getType() {
        case DiffLangLexer.INTEGER:
            node = .literal(.integer(text))
        case DiffLangLexer.HEX_NUMBER:
            guard let value = Int(text.dropFirst(2), radix: 16) else {
                throw ANTLRSemanticLoweringError.invalidLiteral(text, span(of: context))
            }
            node = .literal(.integer(String(value)))
        case DiffLangLexer.FLOAT_NUMBER:
            guard let value = Double(text) else {
                throw ANTLRSemanticLoweringError.invalidLiteral(text, span(of: context))
            }
            node = .literal(.real(value))
        case DiffLangLexer.STRING:
            guard let data = text.data(using: .utf8),
                  let value = try? JSONDecoder().decode(String.self, from: data) else {
                throw ANTLRSemanticLoweringError.invalidLiteral(text, span(of: context))
            }
            node = .literal(.string(value))
        case DiffLangLexer.TRUE:
            node = .literal(.boolean(true))
        case DiffLangLexer.FALSE:
            node = .literal(.boolean(false))
        default:
            throw ANTLRSemanticLoweringError.invalidLiteral(text, span(of: context))
        }
        return leaf(node, in: context)
    }

    private func lowerOnlyChild(_ context: ParserRuleContext) throws -> LoweredNode {
        guard let child = childContexts(context).first else {
            throw ANTLRSemanticLoweringError.malformedParseTree(
                "\(ruleName(context.getRuleIndex())) had no semantic child"
            )
        }
        return try lower(child).respanned(span(of: context))
    }

    private func application(
        _ symbol: SymbolID,
        _ arguments: [LoweredNode],
        span: SemanticSourceSpan
    ) -> LoweredNode {
        .application(symbol, arguments, span: span)
    }

    private func leaf(_ node: SemanticNode, in context: ParserRuleContext) -> LoweredNode {
        .leaf(node, span: span(of: context))
    }

    private func symbol(
        for token: Token,
        span: SemanticSourceSpan
    ) throws -> SymbolID {
        switch token.getType() {
        case DiffLangLexer.OROR: SemanticSymbols.logicOr
        case DiffLangLexer.XORXOR: SemanticSymbols.logicXor
        case DiffLangLexer.ANDAND: SemanticSymbols.logicAnd
        case DiffLangLexer.BIT_OR: SemanticSymbols.bitwiseOr
        case DiffLangLexer.BIT_XOR: SemanticSymbols.bitwiseXor
        case DiffLangLexer.BIT_AND: SemanticSymbols.bitwiseAnd
        case DiffLangLexer.EQEQ: SemanticSymbols.relationEqual
        case DiffLangLexer.NEQ: SemanticSymbols.relationNotEqual
        case DiffLangLexer.LT: SemanticSymbols.relationLess
        case DiffLangLexer.LE: SemanticSymbols.relationLessEqual
        case DiffLangLexer.GT: SemanticSymbols.relationGreater
        case DiffLangLexer.GE: SemanticSymbols.relationGreaterEqual
        case DiffLangLexer.SPACESHIP: SemanticSymbols.relationCompare
        case DiffLangLexer.LSHIFT: SemanticSymbols.bitwiseShiftLeft
        case DiffLangLexer.RSHIFT: SemanticSymbols.bitwiseShiftRight
        case DiffLangLexer.PLUS: SemanticSymbols.arithmeticAdd
        case DiffLangLexer.MINUS: SemanticSymbols.arithmeticSubtract
        case DiffLangLexer.STAR: SemanticSymbols.arithmeticMultiply
        case DiffLangLexer.DIV: SemanticSymbols.arithmeticIntegerDivide
        case DiffLangLexer.SLASH: SemanticSymbols.arithmeticDivide
        case DiffLangLexer.MOD: SemanticSymbols.arithmeticRemainder
        case DiffLangLexer.TENSOR_PRODUCT: SemanticSymbols.geometryTensorProduct
        default:
            throw ANTLRSemanticLoweringError.unsupportedConstruct(
                token.getText() ?? "operator",
                span
            )
        }
    }

    private func span(of context: ParserRuleContext) -> SemanticSourceSpan {
        guard let start = context.getStart(), let stop = context.getStop() else {
            return SemanticSourceSpan(
                start: .unknown,
                end: .unknown,
                scalarOffset: 0,
                scalarLength: 0,
                utf16Location: 0,
                utf16Length: 0
            )
        }
        let scalarStart = max(0, start.getStartIndex())
        let scalarStop = max(scalarStart - 1, stop.getStopIndex())
        let scalarLength = max(0, scalarStop - scalarStart + 1)
        let utf16Start = utf16Offset(forScalarOffset: scalarStart)
        let utf16End = utf16Offset(forScalarOffset: scalarStart + scalarLength)
        let stopTextLength = stop.getText()?.unicodeScalars.count ?? 0
        return SemanticSourceSpan(
            start: SourceLocation(
                line: start.getLine(),
                column: start.getCharPositionInLine() + 1
            ),
            end: SourceLocation(
                line: stop.getLine(),
                column: stop.getCharPositionInLine() + stopTextLength + 1
            ),
            scalarOffset: scalarStart,
            scalarLength: scalarLength,
            utf16Location: utf16Start,
            utf16Length: utf16End - utf16Start
        )
    }

    private func utf16Offset(forScalarOffset offset: Int) -> Int {
        let scalars = source.unicodeScalars
        let clamped = min(max(0, offset), scalars.count)
        let index = scalars.index(scalars.startIndex, offsetBy: clamped)
        return String(scalars[..<index]).utf16.count
    }

    private func childContexts(_ context: ParserRuleContext) -> [ParserRuleContext] {
        (context.children ?? []).compactMap { $0 as? ParserRuleContext }
    }

    private func directTokens(_ context: ParserRuleContext) -> [Token] {
        (context.children ?? []).compactMap { ($0 as? TerminalNode)?.getSymbol() }
    }

    private func compactText(_ context: ParserRuleContext) -> String {
        tokens(context).compactMap { $0.getText() }.joined()
    }

    private func tokens(_ tree: ParseTree) -> [Token] {
        if let terminal = tree as? TerminalNode, let token = terminal.getSymbol() {
            return [token]
        }
        var result: [Token] = []
        for index in 0..<tree.getChildCount() {
            if let child = tree.getChild(index) as? ParseTree {
                result.append(contentsOf: tokens(child))
            }
        }
        return result
    }

    private func ruleName(_ index: Int) -> String {
        DiffLangParser.ruleNames.indices.contains(index)
            ? DiffLangParser.ruleNames[index]
            : "rule #\(index)"
    }
}
