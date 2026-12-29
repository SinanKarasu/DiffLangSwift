import Foundation
import ANTLRLanguageCore
@preconcurrency import Antlr4

public struct GeometryParameter: Hashable, Codable, Sendable {
    public let name: String
    public let domain: String
}

/// One statement of the canonical geometry entry rule. Expressions are ordinary
/// ``SemanticNode`` trees, shared with type checking, rendering, and computation
/// backends. A statement holds at most one expression; `sourceMap` locates each
/// occurrence inside it.
public struct GeometryStatement: Hashable, Codable, Sendable {
    public enum Form: Hashable, Codable, Sendable {
        case manifold(name: String, dimension: Int)
        case chart(ManifoldChart)
        /// `condition` is written in the coordinates of `chart`.
        case openSubset(name: String, chart: String, condition: SemanticNode)
        /// `maps` is a list holding the target coordinates as a list and, when an
        /// inverse is given, the source coordinates as a second list.
        case transition(source: String, target: String, maps: SemanticNode)
        case binding(name: String, mutable: Bool, value: SemanticNode)
        case assignment(name: String, value: SemanticNode)
        /// `laterParameters` holds the second and further lists of a family, such as
        /// `(t: Real)` in `map ellipse(a: Real, b: Real)(t: Real) → E`.
        case map(name: String, parameters: [GeometryParameter], codomain: String,
                 chart: String?, body: SemanticNode, laterParameters: [[GeometryParameter]]? = nil)
        case expression(SemanticNode)
    }
    public let form: Form
    public let source: SourceLocation
    /// Empty for declarations, which contain no expression.
    public let sourceMap: SemanticSourceMap
}

public struct GeometryProgram: Hashable, Codable, Sendable {
    /// Version 2 stores expressions as `SemanticNode`; version 1 used a separate
    /// expression tree and is not decoded.
    public static let currentFormatVersion = 2

    public let formatVersion: Int
    public let statements: [GeometryStatement]
}

public struct GeometryProgramParser: Sendable {
    public init() {}

    public func parse(_ source: String) throws -> GeometryProgram {
        let assessment = DiffLangSyntaxService().assess(source, as: .geometryProgram)
        guard assessment.disposition == .complete else {
            throw ANTLRSemanticLoweringError.syntax(assessment)
        }
        return try ANTLRRuntimeAccess.withLock {
            let lexer = DiffLangLexer(ANTLRInputStream(source))
            lexer.removeErrorListeners()
            let parser = try DiffLangParser(CommonTokenStream(lexer))
            parser.removeErrorListeners()
            let root = try parser.geometryProgram()
            let builder = GeometryASTBuilder(source: source)
            let statements = try root.geometryStatement().map { context in
                let location = builder.span(context).start
                let form: GeometryStatement.Form
                var sourceMap = SemanticSourceMap()
                if context.MANIFOLD() != nil {
                    guard let dimension = Int(context.INTEGER()!.getText()) else {
                        throw GeometricDialectError("Manifold dimension exceeds integer range.", source: location)
                    }
                    form = .manifold(name: context.identifier()!.getText(), dimension: dimension)
                } else if let chart = context.chartDeclaration() {
                    form = .chart(try builder.chart(chart))
                } else if let subset = context.openSubset() {
                    let condition = try builder.expression(subset.cleanExpression()!)
                    sourceMap = condition.sourceMap
                    form = .openSubset(name: subset.identifier(0)!.getText(), chart: subset.identifier(1)!.getText(),
                                       condition: condition.node)
                } else if let transition = context.chartTransition() {
                    let maps = LoweredNode.application(SemanticSymbols.list,
                        try transition.cleanExpression().map(builder.expression), span: builder.span(transition))
                    sourceMap = maps.sourceMap
                    form = .transition(source: transition.identifier(0)!.getText(),
                                       target: transition.identifier(1)!.getText(), maps: maps.node)
                } else if let map = context.geometryMap() {
                    let names = map.identifier().map { $0.getText() }
                    let lists = map.geometryParameterList().map { list in
                        list.geometryParameters()?.geometryParameter().map {
                            GeometryParameter(name: $0.identifier(0)!.getText(),
                                              domain: $0.identifier(1)!.getText())
                        } ?? []
                    }
                    let body = try builder.expression(map.cleanExpression()!)
                    sourceMap = body.sourceMap
                    form = .map(name: names[0], parameters: lists.first ?? [],
                        codomain: map.ARROW() == nil ? "Real" : names[names.count - 1],
                        chart: map.ON() == nil ? nil : names[1],
                        body: body.node, laterParameters: lists.count > 1 ? Array(lists.dropFirst()) : nil)
                } else if let value = context.cleanExpression() {
                    let lowered = try builder.expression(value)
                    let expression = lowered.node
                    sourceMap = lowered.sourceMap
                    if let name = context.identifier()?.getText() {
                        if context.LET() != nil || context.VAR() != nil {
                            form = .binding(name: name, mutable: context.VAR() != nil, value: expression)
                        } else {
                            form = .assignment(name: name, value: expression)
                        }
                    } else {
                        form = .expression(expression)
                    }
                } else {
                    throw GeometricDialectError("Unsupported geometry statement.", source: location)
                }
                return GeometryStatement(form: form, source: location, sourceMap: sourceMap)
            }
            return GeometryProgram(formatVersion: GeometryProgram.currentFormatVersion, statements: statements)
        }
    }
}

/// A bound is ±∞ or a constant expression such as `2*π`. Nil if it is neither.
func coordinateBoundValue(_ context: DiffLangParser.CoordinateBoundContext, source: String) -> Double? {
    if context.INFINITY() != nil { return context.MINUS() != nil ? -.infinity : .infinity }
    guard let expression = context.cleanAdditive(),
          let node = try? GeometryASTBuilder(source: source).expression(expression).node else { return nil }
    return try? ScalarKernel(outputs: [node], parameters: []).evaluate([])?[0]
}

private struct GeometryASTBuilder {
    let source: String

    func span(_ context: ParserRuleContext) -> SemanticSourceSpan {
        let start = context.getStart()!
        return span(from: start, to: context.getStop() ?? start)
    }

    func span(from start: Token, to stop: Token) -> SemanticSourceSpan {
        let lower = max(0, start.getStartIndex())
        let upper = max(lower, stop.getStopIndex() + 1)
        let scalars = source.unicodeScalars
        let prefix = String(scalars.prefix(lower))
        let body = String(scalars.dropFirst(lower).prefix(upper - lower))
        let endParts = body.split(separator: "\n", omittingEmptySubsequences: false)
        let endColumn = endParts.count > 1
            ? (endParts.last?.unicodeScalars.count ?? 0) + 1
            : start.getCharPositionInLine() + body.unicodeScalars.count + 1
        return SemanticSourceSpan(
            start: SourceLocation(line: start.getLine(), column: start.getCharPositionInLine() + 1),
            end: SourceLocation(line: start.getLine() + endParts.count - 1, column: endColumn),
            scalarOffset: lower, scalarLength: upper - lower,
            utf16Location: prefix.utf16.count, utf16Length: body.utf16.count)
    }

    func chart(_ context: DiffLangParser.ChartDeclarationContext) throws -> ManifoldChart {
        let coordinates = try context.chartCoordinate().map { coordinate in
            let bounds = coordinate.coordinateBound()
            func bound(_ index: Int) throws -> Double {
                guard let value = coordinateBoundValue(bounds[index], source: source) else {
                    throw GeometricDialectError("Coordinate bounds must be finite constants or explicit infinity.",
                                                source: span(coordinate).start)
                }
                return value
            }
            let lower = bounds.isEmpty ? -Double.infinity : try bound(0)
            let upper = bounds.isEmpty ? Double.infinity : try bound(1)
            guard lower < upper else {
                throw GeometricDialectError("Coordinate range must be open and nonempty.", source: span(coordinate).start)
            }
            return ChartCoordinate(name: coordinate.identifier()!.getText(),
                lowerBound: lower.isInfinite ? nil : lower,
                upperBound: upper.isInfinite ? nil : upper)
        }
        return ManifoldChart(name: context.identifier(0)!.getText(),
            manifold: context.identifier(1)!.getText(), coordinates: coordinates,
            source: span(context).start)
    }

    func expression(_ context: ParserRuleContext) throws -> LoweredNode {
        let range = span(context)
        let children = (context.children ?? []).compactMap { $0 as? ParserRuleContext }
        if let primary = context as? DiffLangParser.CleanPrimaryContext {
            if let number = primary.INTEGER()?.getText() {
                return .leaf(.literal(.integer(number)), span: range)
            }
            if let number = primary.FLOAT_NUMBER()?.getText() {
                return .leaf(try realLiteral(number, span: range), span: range)
            }
            if primary.TRUE() != nil || primary.FALSE() != nil {
                return .leaf(.literal(.boolean(primary.TRUE() != nil)), span: range)
            }
            if let name = primary.cleanName() { return .leaf(.variable(name.getText()), span: range) }
            if primary.LBRACK() != nil {
                let elements = try (primary.cleanElements()?.cleanExpression() ?? []).map(expression)
                return .application(SemanticSymbols.list, elements, span: range)
            }
            // Include the parentheses, so a diagnostic selects what was written.
            return try expression(primary.cleanExpression()!).respanned(range)
        }
        if let postfix = context as? DiffLangParser.CleanPostfixContext {
            var value = try expression(postfix.cleanPrimary()!)
            for suffix in postfix.cleanSuffix() {
                let extent = span(from: context.getStart()!, to: suffix.getStop()!)
                if let index = suffix.cleanExpression() {
                    value = .application(SemanticSymbols.collectionIndex,
                                         [value, try expression(index)], span: extent)
                } else {
                    value = try call(value, suffix.cleanArguments()?.cleanArgument() ?? [], span: extent)
                }
            }
            return value
        }
        if let unary = context as? DiffLangParser.CleanUnaryContext,
           let operand = unary.cleanUnary() {
            return .application(try operation(context.getStart()!, unary: true, span: range),
                                [try expression(operand)], span: range)
        }
        // All remaining expression rules have an operand/operator/operand form.
        guard let first = children.first else {
            throw GeometricDialectError("Malformed expression tree.", source: range.start)
        }
        var result = try expression(first)
        let operators = (context.children ?? []).compactMap { ($0 as? TerminalNode)?.getSymbol() }
            .filter { $0.getType() != DiffLangLexer.EOL }
        for (index, child) in children.dropFirst().enumerated() {
            result = .application(
                try operation(operators[index], unary: false, span: range),
                [result, try expression(child)],
                span: span(from: context.getStart()!, to: child.getStop()!))
        }
        return result
    }

    /// `f(a, b, step = h)` becomes an application of `f`'s own symbol when `f` is
    /// built in, and `geometry.apply(f, a, b)` when it must be looked up at run
    /// time. Named arguments are attributes, so they never change operator arity.
    private func call(_ callee: LoweredNode, _ arguments: [DiffLangParser.CleanArgumentContext],
                      span: SemanticSourceSpan) throws -> LoweredNode {
        var positional: [LoweredNode] = []
        var named: [(SymbolID, LoweredNode)] = []
        for argument in arguments {
            let value = try expression(argument.cleanExpression()!)
            if let label = (argument.identifier()?.getText() ?? argument.STEP()?.getText()) {
                let key = SemanticSymbols.namedArgument(label)
                guard !named.contains(where: { $0.0 == key }) else {
                    throw GeometricDialectError("Duplicate argument '\(label)'.", source: value.span.start)
                }
                named.append((key, value))
            } else {
                guard named.isEmpty else {
                    throw GeometricDialectError("Positional argument follows a named argument.", source: span.start)
                }
                positional.append(value)
            }
        }
        let application: LoweredNode
        if case .variable(let name) = callee.node, let symbol = GeometryBuiltins.symbol(named: name.name) {
            application = .application(symbol, positional, span: span)
        } else {
            application = .application(SemanticSymbols.geometryApply, [callee] + positional, span: span)
        }
        return named.isEmpty ? application : application.attributed(named)
    }

    /// Reals are stored as binary64. A spelling with more digits than binary64
    /// holds is kept as an attribute, so an exact backend does not lose it.
    private func realLiteral(_ text: String, span: SemanticSourceSpan) throws -> SemanticNode {
        guard let value = Double(text), value.isFinite else {
            throw GeometricDialectError("Literal exceeds reference binary64 range.", source: span.start)
        }
        let node = SemanticNode.real(value)
        let posix = Locale(identifier: "en_US_POSIX")
        if let written = Decimal(string: text, locale: posix),
           written == Decimal(string: String(value), locale: posix) {
            return node
        }
        return .attributed(node, attributes: [
            SemanticAttribute(key: SemanticSymbols.literalSpelling, value: .string(text))
        ])
    }

    private func operation(_ token: Token, unary: Bool, span: SemanticSourceSpan) throws -> SymbolID {
        switch token.getType() {
        case DiffLangLexer.PLUS: return unary ? SemanticSymbols.arithmeticPositive : SemanticSymbols.arithmeticAdd
        case DiffLangLexer.MINUS: return unary ? SemanticSymbols.arithmeticNegate : SemanticSymbols.arithmeticSubtract
        case DiffLangLexer.BANG where unary: return SemanticSymbols.logicNot
        case DiffLangLexer.STAR: return SemanticSymbols.arithmeticMultiply
        case DiffLangLexer.SLASH: return SemanticSymbols.arithmeticDivide
        case DiffLangLexer.POW: return SemanticSymbols.arithmeticPower
        case DiffLangLexer.OROR: return SemanticSymbols.logicOr
        case DiffLangLexer.ANDAND: return SemanticSymbols.logicAnd
        case DiffLangLexer.EQEQ: return SemanticSymbols.relationEqual
        case DiffLangLexer.NEQ: return SemanticSymbols.relationNotEqual
        case DiffLangLexer.LT: return SemanticSymbols.relationLess
        case DiffLangLexer.LE: return SemanticSymbols.relationLessEqual
        case DiffLangLexer.GT: return SemanticSymbols.relationGreater
        case DiffLangLexer.GE: return SemanticSymbols.relationGreaterEqual
        default:
            throw GeometricDialectError("Unsupported operator '\(token.getText() ?? "?")'.", source: span.start)
        }
    }
}
