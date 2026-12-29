// Generated from DiffLangParser.g4 by ANTLR 4.13.2
@preconcurrency import Antlr4

internal class DiffLangParser: Parser {

    internal static let _decisionToDFA: [DFA] = {
          var decisionToDFA = [DFA]()
          let length = DiffLangParser._ATN.getNumberOfDecisions()
          for i in 0..<length {
            decisionToDFA.append(DFA(DiffLangParser._ATN.getDecisionState(i)!, i))
           }
           return decisionToDFA
     }()

    internal static let _sharedContextCache = PredictionContextCache()

    internal
    enum Tokens: Int {
        case EOF = -1, MANIFOLD = 1, MAP = 2, ARROW = 3, CHART = 4, OPEN = 5,
                 WHERE = 6, TRANSITION = 7, INVERSE = 8, COORDINATES = 9,
                 IN = 10, INFINITY = 11, DIMENSION = 12, POINT = 13, ON = 14,
                 METRIC = 15, VECTOR = 16, COVECTOR = 17, TENSOR = 18, TYPE = 19,
                 AT = 20, SCALAR = 21, FIELD = 22, LET = 23, VAR = 24, PROGRAM = 25,
                 SUB = 26, FUNCTION = 27, END = 28, IF = 29, THEN = 30,
                 ELSE = 31, FOR = 32, TO = 33, STEP = 34, NEXT = 35, WHILE = 36,
                 DO = 37, UNTIL = 38, GOTO = 39, GOSUB = 40, RETURN = 41,
                 PRINT = 42, INPUT = 43, READ = 44, DATA = 45, TAB = 46,
                 DIV = 47, TRUE = 48, FALSE = 49, LPAREN = 50, RPAREN = 51,
                 LBRACK = 52, RBRACK = 53, LBRACE = 54, RBRACE = 55, COMMA = 56,
                 COLON = 57, SEMI = 58, DOT = 59, PLUS_ASSIGN = 60, MINUS_ASSIGN = 61,
                 MUL_ASSIGN = 62, BIT_AND_ASSIGN = 63, BIT_OR_ASSIGN = 64,
                 BIT_XOR_ASSIGN = 65, LSHIFT_ASSIGN = 66, RSHIFT_ASSIGN = 67,
                 ASSIGN = 68, EQEQ = 69, NEQ = 70, LE = 71, GE = 72, LT = 73,
                 GT = 74, SPACESHIP = 75, MEMBER_OF = 76, LSHIFT = 77, RSHIFT = 78,
                 ANDAND = 79, OROR = 80, XORXOR = 81, INC = 82, DEC = 83,
                 TENSOR_PRODUCT = 84, NABLA = 85, FLAT = 86, SHARP = 87,
                 PLUS = 88, MINUS = 89, STAR = 90, SLASH = 91, MOD = 92,
                 POW = 93, BANG = 94, BIT_AND = 95, BIT_OR = 96, BIT_XOR = 97,
                 BAR_HASH = 98, HASH_BAR = 99, STRING = 100, UNCLOSED_STRING = 101,
                 HEX_NUMBER = 102, FLOAT_NUMBER = 103, INTEGER = 104, STRING_IDENTIFIER = 105,
                 IDENTIFIER = 106, CURSOR = 107, CONTINUATION = 108, LINE_COMMENT = 109,
                 BLOCK_COMMENT = 110, UNCLOSED_BLOCK_COMMENT = 111, WHITESPACE = 112,
                 EOL = 113, ERROR_CHARACTER = 114
    }

    internal
    static let RULE_geometryProgram = 0, RULE_geometrySeparator = 1, RULE_geometryStatement = 2,
            RULE_openSubset = 3, RULE_chartTransition = 4, RULE_geometryMap = 5,
            RULE_geometryParameterList = 6, RULE_geometryParameters = 7,
            RULE_geometryParameter = 8, RULE_cleanExpression = 9, RULE_cleanOr = 10,
            RULE_cleanAnd = 11, RULE_cleanComparison = 12, RULE_cleanAdditive = 13,
            RULE_cleanMultiplicative = 14, RULE_cleanUnary = 15, RULE_cleanPower = 16,
            RULE_cleanPostfix = 17, RULE_cleanSuffix = 18, RULE_cleanArguments = 19,
            RULE_cleanArgument = 20, RULE_cleanPrimary = 21, RULE_cleanElements = 22,
            RULE_cleanName = 23, RULE_geometricDocument = 24, RULE_geometricLine = 25,
            RULE_geometricDeclaration = 26, RULE_chartDeclaration = 27,
            RULE_chartCoordinate = 28, RULE_coordinateBound = 29, RULE_dimension = 30,
            RULE_expressionUnit = 31, RULE_compilationUnit = 32, RULE_moduleDefinition = 33,
            RULE_programDefinition = 34, RULE_subroutineDefinition = 35,
            RULE_functionDefinition = 36, RULE_parameters = 37, RULE_parameter = 38,
            RULE_moduleBody = 39, RULE_moduleEnd = 40, RULE_statement = 41,
            RULE_bindingDeclaration = 42, RULE_assignmentStatement = 43,
            RULE_lvalue = 44, RULE_assignmentOperator = 45, RULE_printStatement = 46,
            RULE_printItem = 47, RULE_printSeparator = 48, RULE_ifStatement = 49,
            RULE_inlineOrBlockStatement = 50, RULE_forStatement = 51, RULE_whileStatement = 52,
            RULE_gotoStatement = 53, RULE_gosubStatement = 54, RULE_returnStatement = 55,
            RULE_callStatement = 56, RULE_moduleCall = 57, RULE_argumentList = 58,
            RULE_argument = 59, RULE_inputStatement = 60, RULE_readStatement = 61,
            RULE_dataStatement = 62, RULE_ioTarget = 63, RULE_targetLabel = 64,
            RULE_arrayIndices = 65, RULE_valueArray = 66, RULE_valueArrayExpression = 67,
            RULE_expression = 68, RULE_logicalOrExpression = 69, RULE_logicalXorExpression = 70,
            RULE_logicalAndExpression = 71, RULE_bitwiseOrExpression = 72,
            RULE_bitwiseXorExpression = 73, RULE_bitwiseAndExpression = 74,
            RULE_equalityExpression = 75, RULE_relationalExpression = 76,
            RULE_shiftExpression = 77, RULE_additiveExpression = 78, RULE_multiplicativeExpression = 79,
            RULE_powerExpression = 80, RULE_unaryExpression = 81, RULE_primaryExpression = 82,
            RULE_callableName = 83, RULE_literal = 84, RULE_variableReference = 85,
            RULE_identifier = 86, RULE_statementSeparator = 87

    internal
    static let ruleNames: [String] = [
        "geometryProgram", "geometrySeparator", "geometryStatement", "openSubset",
        "chartTransition", "geometryMap", "geometryParameterList", "geometryParameters",
        "geometryParameter", "cleanExpression", "cleanOr", "cleanAnd", "cleanComparison",
        "cleanAdditive", "cleanMultiplicative", "cleanUnary", "cleanPower", "cleanPostfix",
        "cleanSuffix", "cleanArguments", "cleanArgument", "cleanPrimary", "cleanElements",
        "cleanName", "geometricDocument", "geometricLine", "geometricDeclaration",
        "chartDeclaration", "chartCoordinate", "coordinateBound", "dimension",
        "expressionUnit", "compilationUnit", "moduleDefinition", "programDefinition",
        "subroutineDefinition", "functionDefinition", "parameters", "parameter",
        "moduleBody", "moduleEnd", "statement", "bindingDeclaration", "assignmentStatement",
        "lvalue", "assignmentOperator", "printStatement", "printItem", "printSeparator",
        "ifStatement", "inlineOrBlockStatement", "forStatement", "whileStatement",
        "gotoStatement", "gosubStatement", "returnStatement", "callStatement",
        "moduleCall", "argumentList", "argument", "inputStatement", "readStatement",
        "dataStatement", "ioTarget", "targetLabel", "arrayIndices", "valueArray",
        "valueArrayExpression", "expression", "logicalOrExpression", "logicalXorExpression",
        "logicalAndExpression", "bitwiseOrExpression", "bitwiseXorExpression",
        "bitwiseAndExpression", "equalityExpression", "relationalExpression",
        "shiftExpression", "additiveExpression", "multiplicativeExpression", "powerExpression",
        "unaryExpression", "primaryExpression", "callableName", "literal", "variableReference",
        "identifier", "statementSeparator"
    ]

    private static let _LITERAL_NAMES: [String?] = [
        nil, "'manifold'", "'map'", nil, "'chart'", "'open'", "'where'", "'transition'",
        "'inverse'", "'coordinates'", "'in'", nil, "'dimension'", "'point'", "'on'",
        "'metric'", "'vector'", "'covector'", "'tensor'", "'type'", "'at'", "'scalar'",
        "'field'", "'let'", "'var'", "'program'", "'sub'", "'function'", "'end'",
        "'if'", "'then'", "'else'", "'for'", "'to'", "'step'", "'next'", "'while'",
        "'do'", "'until'", "'goto'", "'gosub'", "'return'", "'print'", "'input'",
        "'read'", "'data'", "'tab'", "'div'", "'true'", "'false'", "'('", "')'",
        "'['", "']'", "'{'", "'}'", "','", "':'", "';'", "'.'", "'+='", "'-='",
        "'*='", "'&='", "'|='", "'^='", "'<<='", "'>>='", "'='", "'=='", nil,
        nil, nil, "'<'", "'>'", "'<=>'", "'\\u{2208}'", "'<<'", "'>>'", "'&&'",
        "'||'", "'^^'", "'++'", "'--'", "'\\u{2297}'", "'\\u{2207}'", "'\\u{266D}'",
        "'\\u{266F}'", "'+'", "'-'", "'*'", "'/'", "'%'", "'^'", "'!'", "'&'",
        "'|'", "'xor'", "'|#'", "'#|'", nil, nil, nil, nil, nil, nil, nil, "'\\u{E000}'"
    ]
    private static let _SYMBOLIC_NAMES: [String?] = [
        nil, "MANIFOLD", "MAP", "ARROW", "CHART", "OPEN", "WHERE", "TRANSITION",
        "INVERSE", "COORDINATES", "IN", "INFINITY", "DIMENSION", "POINT", "ON",
        "METRIC", "VECTOR", "COVECTOR", "TENSOR", "TYPE", "AT", "SCALAR", "FIELD",
        "LET", "VAR", "PROGRAM", "SUB", "FUNCTION", "END", "IF", "THEN", "ELSE",
        "FOR", "TO", "STEP", "NEXT", "WHILE", "DO", "UNTIL", "GOTO", "GOSUB",
        "RETURN", "PRINT", "INPUT", "READ", "DATA", "TAB", "DIV", "TRUE", "FALSE",
        "LPAREN", "RPAREN", "LBRACK", "RBRACK", "LBRACE", "RBRACE", "COMMA", "COLON",
        "SEMI", "DOT", "PLUS_ASSIGN", "MINUS_ASSIGN", "MUL_ASSIGN", "BIT_AND_ASSIGN",
        "BIT_OR_ASSIGN", "BIT_XOR_ASSIGN", "LSHIFT_ASSIGN", "RSHIFT_ASSIGN", "ASSIGN",
        "EQEQ", "NEQ", "LE", "GE", "LT", "GT", "SPACESHIP", "MEMBER_OF", "LSHIFT",
        "RSHIFT", "ANDAND", "OROR", "XORXOR", "INC", "DEC", "TENSOR_PRODUCT",
        "NABLA", "FLAT", "SHARP", "PLUS", "MINUS", "STAR", "SLASH", "MOD", "POW",
        "BANG", "BIT_AND", "BIT_OR", "BIT_XOR", "BAR_HASH", "HASH_BAR", "STRING",
        "UNCLOSED_STRING", "HEX_NUMBER", "FLOAT_NUMBER", "INTEGER", "STRING_IDENTIFIER",
        "IDENTIFIER", "CURSOR", "CONTINUATION", "LINE_COMMENT", "BLOCK_COMMENT",
        "UNCLOSED_BLOCK_COMMENT", "WHITESPACE", "EOL", "ERROR_CHARACTER"
    ]
    internal
    static let VOCABULARY = Vocabulary(_LITERAL_NAMES, _SYMBOLIC_NAMES)

    override internal
    func getGrammarFileName() -> String { return "DiffLangParser.g4" }

    override internal
    func getRuleNames() -> [String] { return DiffLangParser.ruleNames }

    override internal
    func getSerializedATN() -> [Int] { return DiffLangParser._serializedATN }

    override internal
    func getATN() -> ATN { return DiffLangParser._ATN }


    override internal
    func getVocabulary() -> Vocabulary {
        return DiffLangParser.VOCABULARY
    }

    override internal
    init(_ input:TokenStream) throws {
        RuntimeMetaData.checkVersion("4.13.2", RuntimeMetaData.VERSION)
        try super.init(input)
        _interp = ParserATNSimulator(self,DiffLangParser._ATN,DiffLangParser._decisionToDFA, DiffLangParser._sharedContextCache)
    }


    internal class GeometryProgramContext: ParserRuleContext {
            internal
            func EOF() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOF.rawValue, 0)
            }
            internal
            func geometrySeparator() -> [GeometrySeparatorContext] {
                return getRuleContexts(GeometrySeparatorContext.self)
            }
            internal
            func geometrySeparator(_ i: Int) -> GeometrySeparatorContext? {
                return getRuleContext(GeometrySeparatorContext.self, i)
            }
            internal
            func geometryStatement() -> [GeometryStatementContext] {
                return getRuleContexts(GeometryStatementContext.self)
            }
            internal
            func geometryStatement(_ i: Int) -> GeometryStatementContext? {
                return getRuleContext(GeometryStatementContext.self, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_geometryProgram
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterGeometryProgram(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitGeometryProgram(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitGeometryProgram(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitGeometryProgram(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func geometryProgram() throws -> GeometryProgramContext {
        var _localctx: GeometryProgramContext
        _localctx = GeometryProgramContext(_ctx, getState())
        try enterRule(_localctx, 0, DiffLangParser.RULE_geometryProgram)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             try enterOuterAlt(_localctx, 1)
             setState(179)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.SEMI.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue) {
                 setState(176)
                 try geometrySeparator()


                 setState(181)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }
             setState(190)
             try _errHandler.sync(self)
             _alt = try getInterpreter().adaptivePredict(_input,2,_ctx)
             while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                 if ( _alt==1 ) {
                     setState(182)
                     try geometryStatement()
                     setState(184)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                     repeat {
                         setState(183)
                         try geometrySeparator()


                         setState(186);
                         try _errHandler.sync(self)
                         _la = try _input.LA(1)
                     } while (_la == DiffLangParser.Tokens.SEMI.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue)


                 }
                 setState(192)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,2,_ctx)
             }
             setState(194)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (((Int64(_la) & ~0x3f) == 0 && ((Int64(1) << _la) & 6473924489511926) != 0) || ((Int64((_la - 88)) & ~0x3f) == 0 && ((Int64(1) << (_la - 88)) & 491587) != 0)) {
                 setState(193)
                 try geometryStatement()

             }

             setState(196)
             try match(DiffLangParser.Tokens.EOF.rawValue)

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class GeometrySeparatorContext: ParserRuleContext {
            internal
            func EOL() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, 0)
            }
            internal
            func SEMI() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.SEMI.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_geometrySeparator
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterGeometrySeparator(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitGeometrySeparator(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitGeometrySeparator(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitGeometrySeparator(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func geometrySeparator() throws -> GeometrySeparatorContext {
        var _localctx: GeometrySeparatorContext
        _localctx = GeometrySeparatorContext(_ctx, getState())
        try enterRule(_localctx, 2, DiffLangParser.RULE_geometrySeparator)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(198)
             _la = try _input.LA(1)
             if (!(_la == DiffLangParser.Tokens.SEMI.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue)) {
             try _errHandler.recoverInline(self)
             }
             else {
                 _errHandler.reportMatch(self)
                 try consume()
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class GeometryStatementContext: ParserRuleContext {
            internal
            func MANIFOLD() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.MANIFOLD.rawValue, 0)
            }
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
            internal
            func DIMENSION() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.DIMENSION.rawValue, 0)
            }
            internal
            func INTEGER() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.INTEGER.rawValue, 0)
            }
            internal
            func chartDeclaration() -> ChartDeclarationContext? {
                return getRuleContext(ChartDeclarationContext.self, 0)
            }
            internal
            func openSubset() -> OpenSubsetContext? {
                return getRuleContext(OpenSubsetContext.self, 0)
            }
            internal
            func chartTransition() -> ChartTransitionContext? {
                return getRuleContext(ChartTransitionContext.self, 0)
            }
            internal
            func geometryMap() -> GeometryMapContext? {
                return getRuleContext(GeometryMapContext.self, 0)
            }
            internal
            func ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ASSIGN.rawValue, 0)
            }
            internal
            func cleanExpression() -> CleanExpressionContext? {
                return getRuleContext(CleanExpressionContext.self, 0)
            }
            internal
            func LET() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LET.rawValue, 0)
            }
            internal
            func VAR() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.VAR.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_geometryStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterGeometryStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitGeometryStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitGeometryStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitGeometryStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func geometryStatement() throws -> GeometryStatementContext {
        var _localctx: GeometryStatementContext
        _localctx = GeometryStatementContext(_ctx, getState())
        try enterRule(_localctx, 4, DiffLangParser.RULE_geometryStatement)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             setState(219)
             try _errHandler.sync(self)
             switch(try getInterpreter().adaptivePredict(_input,4, _ctx)) {
             case 1:
                 try enterOuterAlt(_localctx, 1)
                 setState(200)
                 try match(DiffLangParser.Tokens.MANIFOLD.rawValue)
                 setState(201)
                 try identifier()
                 setState(202)
                 try match(DiffLangParser.Tokens.DIMENSION.rawValue)
                 setState(203)
                 try match(DiffLangParser.Tokens.INTEGER.rawValue)

                 break
             case 2:
                 try enterOuterAlt(_localctx, 2)
                 setState(205)
                 try chartDeclaration()

                 break
             case 3:
                 try enterOuterAlt(_localctx, 3)
                 setState(206)
                 try openSubset()

                 break
             case 4:
                 try enterOuterAlt(_localctx, 4)
                 setState(207)
                 try chartTransition()

                 break
             case 5:
                 try enterOuterAlt(_localctx, 5)
                 setState(208)
                 try geometryMap()

                 break
             case 6:
                 try enterOuterAlt(_localctx, 6)
                 setState(209)
                 _la = try _input.LA(1)
                 if (!(_la == DiffLangParser.Tokens.LET.rawValue || _la == DiffLangParser.Tokens.VAR.rawValue)) {
                 try _errHandler.recoverInline(self)
                 }
                 else {
                     _errHandler.reportMatch(self)
                     try consume()
                 }
                 setState(210)
                 try identifier()
                 setState(211)
                 try match(DiffLangParser.Tokens.ASSIGN.rawValue)
                 setState(212)
                 try cleanExpression()

                 break
             case 7:
                 try enterOuterAlt(_localctx, 7)
                 setState(214)
                 try identifier()
                 setState(215)
                 try match(DiffLangParser.Tokens.ASSIGN.rawValue)
                 setState(216)
                 try cleanExpression()

                 break
             case 8:
                 try enterOuterAlt(_localctx, 8)
                 setState(218)
                 try cleanExpression()

                 break
             default: break
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class OpenSubsetContext: ParserRuleContext {
            internal
            func OPEN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.OPEN.rawValue, 0)
            }
            internal
            func identifier() -> [IdentifierContext] {
                return getRuleContexts(IdentifierContext.self)
            }
            internal
            func identifier(_ i: Int) -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, i)
            }
            internal
            func ON() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ON.rawValue, 0)
            }
            internal
            func WHERE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.WHERE.rawValue, 0)
            }
            internal
            func cleanExpression() -> CleanExpressionContext? {
                return getRuleContext(CleanExpressionContext.self, 0)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_openSubset
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterOpenSubset(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitOpenSubset(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitOpenSubset(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitOpenSubset(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func openSubset() throws -> OpenSubsetContext {
        var _localctx: OpenSubsetContext
        _localctx = OpenSubsetContext(_ctx, getState())
        try enterRule(_localctx, 6, DiffLangParser.RULE_openSubset)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(221)
             try match(DiffLangParser.Tokens.OPEN.rawValue)
             setState(222)
             try identifier()
             setState(223)
             try match(DiffLangParser.Tokens.ON.rawValue)
             setState(224)
             try identifier()
             setState(225)
             try match(DiffLangParser.Tokens.WHERE.rawValue)
             setState(229)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                 setState(226)
                 try match(DiffLangParser.Tokens.EOL.rawValue)


                 setState(231)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }
             setState(232)
             try cleanExpression()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ChartTransitionContext: ParserRuleContext {
            internal
            func TRANSITION() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.TRANSITION.rawValue, 0)
            }
            internal
            func identifier() -> [IdentifierContext] {
                return getRuleContexts(IdentifierContext.self)
            }
            internal
            func identifier(_ i: Int) -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, i)
            }
            internal
            func ARROW() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ARROW.rawValue, 0)
            }
            internal
            func ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ASSIGN.rawValue, 0)
            }
            internal
            func cleanExpression() -> [CleanExpressionContext] {
                return getRuleContexts(CleanExpressionContext.self)
            }
            internal
            func cleanExpression(_ i: Int) -> CleanExpressionContext? {
                return getRuleContext(CleanExpressionContext.self, i)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
            internal
            func INVERSE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.INVERSE.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_chartTransition
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterChartTransition(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitChartTransition(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitChartTransition(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitChartTransition(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func chartTransition() throws -> ChartTransitionContext {
        var _localctx: ChartTransitionContext
        _localctx = ChartTransitionContext(_ctx, getState())
        try enterRule(_localctx, 8, DiffLangParser.RULE_chartTransition)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(234)
             try match(DiffLangParser.Tokens.TRANSITION.rawValue)
             setState(235)
             try identifier()
             setState(236)
             try match(DiffLangParser.Tokens.ARROW.rawValue)
             setState(237)
             try identifier()
             setState(238)
             try match(DiffLangParser.Tokens.ASSIGN.rawValue)
             setState(242)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                 setState(239)
                 try match(DiffLangParser.Tokens.EOL.rawValue)


                 setState(244)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }
             setState(245)
             try cleanExpression()
             setState(260)
             try _errHandler.sync(self)
             switch (try getInterpreter().adaptivePredict(_input,9,_ctx)) {
             case 1:
                 setState(249)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(246)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(251)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(252)
                 try match(DiffLangParser.Tokens.INVERSE.rawValue)
                 setState(256)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(253)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(258)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(259)
                 try cleanExpression()

                 break
             default: break
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class GeometryMapContext: ParserRuleContext {
            internal
            func MAP() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.MAP.rawValue, 0)
            }
            internal
            func identifier() -> [IdentifierContext] {
                return getRuleContexts(IdentifierContext.self)
            }
            internal
            func identifier(_ i: Int) -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, i)
            }
            internal
            func ARROW() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ARROW.rawValue, 0)
            }
            internal
            func ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ASSIGN.rawValue, 0)
            }
            internal
            func cleanExpression() -> CleanExpressionContext? {
                return getRuleContext(CleanExpressionContext.self, 0)
            }
            internal
            func geometryParameterList() -> [GeometryParameterListContext] {
                return getRuleContexts(GeometryParameterListContext.self)
            }
            internal
            func geometryParameterList(_ i: Int) -> GeometryParameterListContext? {
                return getRuleContext(GeometryParameterListContext.self, i)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
            internal
            func ON() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ON.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_geometryMap
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterGeometryMap(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitGeometryMap(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitGeometryMap(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitGeometryMap(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func geometryMap() throws -> GeometryMapContext {
        var _localctx: GeometryMapContext
        _localctx = GeometryMapContext(_ctx, getState())
        try enterRule(_localctx, 10, DiffLangParser.RULE_geometryMap)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             setState(297)
             try _errHandler.sync(self)
             switch(try getInterpreter().adaptivePredict(_input,14, _ctx)) {
             case 1:
                 try enterOuterAlt(_localctx, 1)
                 setState(262)
                 try match(DiffLangParser.Tokens.MAP.rawValue)
                 setState(263)
                 try identifier()
                 setState(265)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 repeat {
                     setState(264)
                     try geometryParameterList()


                     setState(267);
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 } while (_la == DiffLangParser.Tokens.LPAREN.rawValue)
                 setState(269)
                 try match(DiffLangParser.Tokens.ARROW.rawValue)
                 setState(270)
                 try identifier()
                 setState(271)
                 try match(DiffLangParser.Tokens.ASSIGN.rawValue)
                 setState(275)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(272)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(277)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(278)
                 try cleanExpression()

                 break
             case 2:
                 try enterOuterAlt(_localctx, 2)
                 setState(280)
                 try match(DiffLangParser.Tokens.MAP.rawValue)
                 setState(281)
                 try identifier()
                 setState(282)
                 try match(DiffLangParser.Tokens.ON.rawValue)
                 setState(283)
                 try identifier()
                 setState(286)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 if (_la == DiffLangParser.Tokens.ARROW.rawValue) {
                     setState(284)
                     try match(DiffLangParser.Tokens.ARROW.rawValue)
                     setState(285)
                     try identifier()

                 }

                 setState(288)
                 try match(DiffLangParser.Tokens.ASSIGN.rawValue)
                 setState(292)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(289)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(294)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(295)
                 try cleanExpression()

                 break
             default: break
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class GeometryParameterListContext: ParserRuleContext {
            internal
            func LPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LPAREN.rawValue, 0)
            }
            internal
            func RPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RPAREN.rawValue, 0)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
            internal
            func geometryParameters() -> GeometryParametersContext? {
                return getRuleContext(GeometryParametersContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_geometryParameterList
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterGeometryParameterList(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitGeometryParameterList(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitGeometryParameterList(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitGeometryParameterList(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func geometryParameterList() throws -> GeometryParameterListContext {
        var _localctx: GeometryParameterListContext
        _localctx = GeometryParameterListContext(_ctx, getState())
        try enterRule(_localctx, 12, DiffLangParser.RULE_geometryParameterList)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             try enterOuterAlt(_localctx, 1)
             setState(299)
             try match(DiffLangParser.Tokens.LPAREN.rawValue)
             setState(303)
             try _errHandler.sync(self)
             _alt = try getInterpreter().adaptivePredict(_input,15,_ctx)
             while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                 if ( _alt==1 ) {
                     setState(300)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                 }
                 setState(305)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,15,_ctx)
             }
             setState(307)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (((Int64(_la) & ~0x3f) == 0 && ((Int64(1) << _la) & 480) != 0) || _la == DiffLangParser.Tokens.STRING_IDENTIFIER.rawValue || _la == DiffLangParser.Tokens.IDENTIFIER.rawValue) {
                 setState(306)
                 try geometryParameters()

             }

             setState(312)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                 setState(309)
                 try match(DiffLangParser.Tokens.EOL.rawValue)


                 setState(314)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }
             setState(315)
             try match(DiffLangParser.Tokens.RPAREN.rawValue)

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class GeometryParametersContext: ParserRuleContext {
            internal
            func geometryParameter() -> [GeometryParameterContext] {
                return getRuleContexts(GeometryParameterContext.self)
            }
            internal
            func geometryParameter(_ i: Int) -> GeometryParameterContext? {
                return getRuleContext(GeometryParameterContext.self, i)
            }
            internal
            func COMMA() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.COMMA.rawValue)
            }
            internal
            func COMMA(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, i)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_geometryParameters
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterGeometryParameters(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitGeometryParameters(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitGeometryParameters(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitGeometryParameters(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func geometryParameters() throws -> GeometryParametersContext {
        var _localctx: GeometryParametersContext
        _localctx = GeometryParametersContext(_ctx, getState())
        try enterRule(_localctx, 14, DiffLangParser.RULE_geometryParameters)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(317)
             try geometryParameter()
             setState(328)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.COMMA.rawValue) {
                 setState(318)
                 try match(DiffLangParser.Tokens.COMMA.rawValue)
                 setState(322)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(319)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(324)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(325)
                 try geometryParameter()


                 setState(330)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class GeometryParameterContext: ParserRuleContext {
            internal
            func identifier() -> [IdentifierContext] {
                return getRuleContexts(IdentifierContext.self)
            }
            internal
            func identifier(_ i: Int) -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, i)
            }
            internal
            func COLON() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COLON.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_geometryParameter
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterGeometryParameter(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitGeometryParameter(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitGeometryParameter(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitGeometryParameter(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func geometryParameter() throws -> GeometryParameterContext {
        var _localctx: GeometryParameterContext
        _localctx = GeometryParameterContext(_ctx, getState())
        try enterRule(_localctx, 16, DiffLangParser.RULE_geometryParameter)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(331)
             try identifier()
             setState(332)
             try match(DiffLangParser.Tokens.COLON.rawValue)
             setState(333)
             try identifier()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanExpressionContext: ParserRuleContext {
            internal
            func cleanOr() -> CleanOrContext? {
                return getRuleContext(CleanOrContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanExpression() throws -> CleanExpressionContext {
        var _localctx: CleanExpressionContext
        _localctx = CleanExpressionContext(_ctx, getState())
        try enterRule(_localctx, 18, DiffLangParser.RULE_cleanExpression)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(335)
             try cleanOr()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanOrContext: ParserRuleContext {
            internal
            func cleanAnd() -> [CleanAndContext] {
                return getRuleContexts(CleanAndContext.self)
            }
            internal
            func cleanAnd(_ i: Int) -> CleanAndContext? {
                return getRuleContext(CleanAndContext.self, i)
            }
            internal
            func OROR() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.OROR.rawValue)
            }
            internal
            func OROR(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.OROR.rawValue, i)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanOr
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanOr(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanOr(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanOr(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanOr(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanOr() throws -> CleanOrContext {
        var _localctx: CleanOrContext
        _localctx = CleanOrContext(_ctx, getState())
        try enterRule(_localctx, 20, DiffLangParser.RULE_cleanOr)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(337)
             try cleanAnd()
             setState(348)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.OROR.rawValue) {
                 setState(338)
                 try match(DiffLangParser.Tokens.OROR.rawValue)
                 setState(342)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(339)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(344)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(345)
                 try cleanAnd()


                 setState(350)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanAndContext: ParserRuleContext {
            internal
            func cleanComparison() -> [CleanComparisonContext] {
                return getRuleContexts(CleanComparisonContext.self)
            }
            internal
            func cleanComparison(_ i: Int) -> CleanComparisonContext? {
                return getRuleContext(CleanComparisonContext.self, i)
            }
            internal
            func ANDAND() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.ANDAND.rawValue)
            }
            internal
            func ANDAND(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ANDAND.rawValue, i)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanAnd
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanAnd(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanAnd(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanAnd(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanAnd(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanAnd() throws -> CleanAndContext {
        var _localctx: CleanAndContext
        _localctx = CleanAndContext(_ctx, getState())
        try enterRule(_localctx, 22, DiffLangParser.RULE_cleanAnd)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(351)
             try cleanComparison()
             setState(362)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.ANDAND.rawValue) {
                 setState(352)
                 try match(DiffLangParser.Tokens.ANDAND.rawValue)
                 setState(356)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(353)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(358)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(359)
                 try cleanComparison()


                 setState(364)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanComparisonContext: ParserRuleContext {
            internal
            func cleanAdditive() -> [CleanAdditiveContext] {
                return getRuleContexts(CleanAdditiveContext.self)
            }
            internal
            func cleanAdditive(_ i: Int) -> CleanAdditiveContext? {
                return getRuleContext(CleanAdditiveContext.self, i)
            }
            internal
            func EQEQ() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EQEQ.rawValue, 0)
            }
            internal
            func NEQ() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.NEQ.rawValue, 0)
            }
            internal
            func LT() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LT.rawValue, 0)
            }
            internal
            func LE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LE.rawValue, 0)
            }
            internal
            func GT() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.GT.rawValue, 0)
            }
            internal
            func GE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.GE.rawValue, 0)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanComparison
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanComparison(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanComparison(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanComparison(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanComparison(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanComparison() throws -> CleanComparisonContext {
        var _localctx: CleanComparisonContext
        _localctx = CleanComparisonContext(_ctx, getState())
        try enterRule(_localctx, 24, DiffLangParser.RULE_cleanComparison)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(365)
             try cleanAdditive()
             setState(374)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (((Int64((_la - 69)) & ~0x3f) == 0 && ((Int64(1) << (_la - 69)) & 63) != 0)) {
                 setState(366)
                 _la = try _input.LA(1)
                 if (!(((Int64((_la - 69)) & ~0x3f) == 0 && ((Int64(1) << (_la - 69)) & 63) != 0))) {
                 try _errHandler.recoverInline(self)
                 }
                 else {
                     _errHandler.reportMatch(self)
                     try consume()
                 }
                 setState(370)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(367)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(372)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(373)
                 try cleanAdditive()

             }


        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanAdditiveContext: ParserRuleContext {
            internal
            func cleanMultiplicative() -> [CleanMultiplicativeContext] {
                return getRuleContexts(CleanMultiplicativeContext.self)
            }
            internal
            func cleanMultiplicative(_ i: Int) -> CleanMultiplicativeContext? {
                return getRuleContext(CleanMultiplicativeContext.self, i)
            }
            internal
            func PLUS() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.PLUS.rawValue)
            }
            internal
            func PLUS(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.PLUS.rawValue, i)
            }
            internal
            func MINUS() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.MINUS.rawValue)
            }
            internal
            func MINUS(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.MINUS.rawValue, i)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanAdditive
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanAdditive(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanAdditive(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanAdditive(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanAdditive(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanAdditive() throws -> CleanAdditiveContext {
        var _localctx: CleanAdditiveContext
        _localctx = CleanAdditiveContext(_ctx, getState())
        try enterRule(_localctx, 26, DiffLangParser.RULE_cleanAdditive)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(376)
             try cleanMultiplicative()
             setState(387)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.PLUS.rawValue || _la == DiffLangParser.Tokens.MINUS.rawValue) {
                 setState(377)
                 _la = try _input.LA(1)
                 if (!(_la == DiffLangParser.Tokens.PLUS.rawValue || _la == DiffLangParser.Tokens.MINUS.rawValue)) {
                 try _errHandler.recoverInline(self)
                 }
                 else {
                     _errHandler.reportMatch(self)
                     try consume()
                 }
                 setState(381)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(378)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(383)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(384)
                 try cleanMultiplicative()


                 setState(389)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanMultiplicativeContext: ParserRuleContext {
            internal
            func cleanUnary() -> [CleanUnaryContext] {
                return getRuleContexts(CleanUnaryContext.self)
            }
            internal
            func cleanUnary(_ i: Int) -> CleanUnaryContext? {
                return getRuleContext(CleanUnaryContext.self, i)
            }
            internal
            func STAR() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.STAR.rawValue)
            }
            internal
            func STAR(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.STAR.rawValue, i)
            }
            internal
            func SLASH() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.SLASH.rawValue)
            }
            internal
            func SLASH(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.SLASH.rawValue, i)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanMultiplicative
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanMultiplicative(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanMultiplicative(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanMultiplicative(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanMultiplicative(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanMultiplicative() throws -> CleanMultiplicativeContext {
        var _localctx: CleanMultiplicativeContext
        _localctx = CleanMultiplicativeContext(_ctx, getState())
        try enterRule(_localctx, 28, DiffLangParser.RULE_cleanMultiplicative)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(390)
             try cleanUnary()
             setState(401)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.STAR.rawValue || _la == DiffLangParser.Tokens.SLASH.rawValue) {
                 setState(391)
                 _la = try _input.LA(1)
                 if (!(_la == DiffLangParser.Tokens.STAR.rawValue || _la == DiffLangParser.Tokens.SLASH.rawValue)) {
                 try _errHandler.recoverInline(self)
                 }
                 else {
                     _errHandler.reportMatch(self)
                     try consume()
                 }
                 setState(395)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(392)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(397)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(398)
                 try cleanUnary()


                 setState(403)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanUnaryContext: ParserRuleContext {
            internal
            func cleanUnary() -> CleanUnaryContext? {
                return getRuleContext(CleanUnaryContext.self, 0)
            }
            internal
            func PLUS() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.PLUS.rawValue, 0)
            }
            internal
            func MINUS() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.MINUS.rawValue, 0)
            }
            internal
            func BANG() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.BANG.rawValue, 0)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
            internal
            func cleanPower() -> CleanPowerContext? {
                return getRuleContext(CleanPowerContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanUnary
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanUnary(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanUnary(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanUnary(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanUnary(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanUnary() throws -> CleanUnaryContext {
        var _localctx: CleanUnaryContext
        _localctx = CleanUnaryContext(_ctx, getState())
        try enterRule(_localctx, 30, DiffLangParser.RULE_cleanUnary)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             setState(413)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .PLUS:fallthrough
             case .MINUS:fallthrough
             case .BANG:
                 try enterOuterAlt(_localctx, 1)
                 setState(404)
                 _la = try _input.LA(1)
                 if (!(((Int64((_la - 88)) & ~0x3f) == 0 && ((Int64(1) << (_la - 88)) & 67) != 0))) {
                 try _errHandler.recoverInline(self)
                 }
                 else {
                     _errHandler.reportMatch(self)
                     try consume()
                 }
                 setState(408)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(405)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(410)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(411)
                 try cleanUnary()

                 break
             case .OPEN:fallthrough
             case .WHERE:fallthrough
             case .TRANSITION:fallthrough
             case .INVERSE:fallthrough
             case .COORDINATES:fallthrough
             case .TRUE:fallthrough
             case .FALSE:fallthrough
             case .LPAREN:fallthrough
             case .LBRACK:fallthrough
             case .FLOAT_NUMBER:fallthrough
             case .INTEGER:fallthrough
             case .STRING_IDENTIFIER:fallthrough
             case .IDENTIFIER:
                 try enterOuterAlt(_localctx, 2)
                 setState(412)
                 try cleanPower()

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanPowerContext: ParserRuleContext {
            internal
            func cleanPostfix() -> CleanPostfixContext? {
                return getRuleContext(CleanPostfixContext.self, 0)
            }
            internal
            func POW() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.POW.rawValue, 0)
            }
            internal
            func cleanUnary() -> CleanUnaryContext? {
                return getRuleContext(CleanUnaryContext.self, 0)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanPower
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanPower(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanPower(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanPower(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanPower(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanPower() throws -> CleanPowerContext {
        var _localctx: CleanPowerContext
        _localctx = CleanPowerContext(_ctx, getState())
        try enterRule(_localctx, 32, DiffLangParser.RULE_cleanPower)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(415)
             try cleanPostfix()
             setState(424)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (_la == DiffLangParser.Tokens.POW.rawValue) {
                 setState(416)
                 try match(DiffLangParser.Tokens.POW.rawValue)
                 setState(420)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(417)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(422)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(423)
                 try cleanUnary()

             }


        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanPostfixContext: ParserRuleContext {
            internal
            func cleanPrimary() -> CleanPrimaryContext? {
                return getRuleContext(CleanPrimaryContext.self, 0)
            }
            internal
            func cleanSuffix() -> [CleanSuffixContext] {
                return getRuleContexts(CleanSuffixContext.self)
            }
            internal
            func cleanSuffix(_ i: Int) -> CleanSuffixContext? {
                return getRuleContext(CleanSuffixContext.self, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanPostfix
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanPostfix(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanPostfix(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanPostfix(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanPostfix(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanPostfix() throws -> CleanPostfixContext {
        var _localctx: CleanPostfixContext
        _localctx = CleanPostfixContext(_ctx, getState())
        try enterRule(_localctx, 34, DiffLangParser.RULE_cleanPostfix)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(426)
             try cleanPrimary()
             setState(430)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.LPAREN.rawValue || _la == DiffLangParser.Tokens.LBRACK.rawValue) {
                 setState(427)
                 try cleanSuffix()


                 setState(432)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanSuffixContext: ParserRuleContext {
            internal
            func LPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LPAREN.rawValue, 0)
            }
            internal
            func RPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RPAREN.rawValue, 0)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
            internal
            func cleanArguments() -> CleanArgumentsContext? {
                return getRuleContext(CleanArgumentsContext.self, 0)
            }
            internal
            func LBRACK() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LBRACK.rawValue, 0)
            }
            internal
            func cleanExpression() -> CleanExpressionContext? {
                return getRuleContext(CleanExpressionContext.self, 0)
            }
            internal
            func RBRACK() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RBRACK.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanSuffix
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanSuffix(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanSuffix(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanSuffix(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanSuffix(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanSuffix() throws -> CleanSuffixContext {
        var _localctx: CleanSuffixContext
        _localctx = CleanSuffixContext(_ctx, getState())
        try enterRule(_localctx, 36, DiffLangParser.RULE_cleanSuffix)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             setState(466)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .LPAREN:
                 try enterOuterAlt(_localctx, 1)
                 setState(433)
                 try match(DiffLangParser.Tokens.LPAREN.rawValue)
                 setState(437)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,35,_ctx)
                 while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                     if ( _alt==1 ) {
                         setState(434)
                         try match(DiffLangParser.Tokens.EOL.rawValue)


                     }
                     setState(439)
                     try _errHandler.sync(self)
                     _alt = try getInterpreter().adaptivePredict(_input,35,_ctx)
                 }
                 setState(441)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 if (((Int64(_la) & ~0x3f) == 0 && ((Int64(1) << _la) & 6473941644215264) != 0) || ((Int64((_la - 88)) & ~0x3f) == 0 && ((Int64(1) << (_la - 88)) & 491587) != 0)) {
                     setState(440)
                     try cleanArguments()

                 }

                 setState(446)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(443)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(448)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(449)
                 try match(DiffLangParser.Tokens.RPAREN.rawValue)

                 break

             case .LBRACK:
                 try enterOuterAlt(_localctx, 2)
                 setState(450)
                 try match(DiffLangParser.Tokens.LBRACK.rawValue)
                 setState(454)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(451)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(456)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(457)
                 try cleanExpression()
                 setState(461)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(458)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(463)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(464)
                 try match(DiffLangParser.Tokens.RBRACK.rawValue)

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanArgumentsContext: ParserRuleContext {
            internal
            func cleanArgument() -> [CleanArgumentContext] {
                return getRuleContexts(CleanArgumentContext.self)
            }
            internal
            func cleanArgument(_ i: Int) -> CleanArgumentContext? {
                return getRuleContext(CleanArgumentContext.self, i)
            }
            internal
            func COMMA() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.COMMA.rawValue)
            }
            internal
            func COMMA(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, i)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanArguments
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanArguments(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanArguments(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanArguments(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanArguments(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanArguments() throws -> CleanArgumentsContext {
        var _localctx: CleanArgumentsContext
        _localctx = CleanArgumentsContext(_ctx, getState())
        try enterRule(_localctx, 38, DiffLangParser.RULE_cleanArguments)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(468)
             try cleanArgument()
             setState(479)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.COMMA.rawValue) {
                 setState(469)
                 try match(DiffLangParser.Tokens.COMMA.rawValue)
                 setState(473)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(470)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(475)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(476)
                 try cleanArgument()


                 setState(481)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanArgumentContext: ParserRuleContext {
            internal
            func cleanExpression() -> CleanExpressionContext? {
                return getRuleContext(CleanExpressionContext.self, 0)
            }
            internal
            func ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ASSIGN.rawValue, 0)
            }
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
            internal
            func STEP() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.STEP.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanArgument
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanArgument(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanArgument(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanArgument(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanArgument(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanArgument() throws -> CleanArgumentContext {
        var _localctx: CleanArgumentContext
        _localctx = CleanArgumentContext(_ctx, getState())
        try enterRule(_localctx, 40, DiffLangParser.RULE_cleanArgument)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(487)
             try _errHandler.sync(self)
             switch (try getInterpreter().adaptivePredict(_input,44,_ctx)) {
             case 1:
                 setState(484)
                 try _errHandler.sync(self)
                 switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
                 case .OPEN:fallthrough
                 case .WHERE:fallthrough
                 case .TRANSITION:fallthrough
                 case .INVERSE:fallthrough
                 case .STRING_IDENTIFIER:fallthrough
                 case .IDENTIFIER:
                     setState(482)
                     try identifier()

                     break

                 case .STEP:
                     setState(483)
                     try match(DiffLangParser.Tokens.STEP.rawValue)

                     break
                 default:
                     throw ANTLRException.recognition(e: NoViableAltException(self))
                 }
                 setState(486)
                 try match(DiffLangParser.Tokens.ASSIGN.rawValue)

                 break
             default: break
             }
             setState(489)
             try cleanExpression()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanPrimaryContext: ParserRuleContext {
            internal
            func INTEGER() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.INTEGER.rawValue, 0)
            }
            internal
            func FLOAT_NUMBER() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.FLOAT_NUMBER.rawValue, 0)
            }
            internal
            func TRUE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.TRUE.rawValue, 0)
            }
            internal
            func FALSE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.FALSE.rawValue, 0)
            }
            internal
            func cleanName() -> CleanNameContext? {
                return getRuleContext(CleanNameContext.self, 0)
            }
            internal
            func LBRACK() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LBRACK.rawValue, 0)
            }
            internal
            func RBRACK() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RBRACK.rawValue, 0)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
            internal
            func cleanElements() -> CleanElementsContext? {
                return getRuleContext(CleanElementsContext.self, 0)
            }
            internal
            func LPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LPAREN.rawValue, 0)
            }
            internal
            func cleanExpression() -> CleanExpressionContext? {
                return getRuleContext(CleanExpressionContext.self, 0)
            }
            internal
            func RPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RPAREN.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanPrimary
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanPrimary(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanPrimary(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanPrimary(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanPrimary(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanPrimary() throws -> CleanPrimaryContext {
        var _localctx: CleanPrimaryContext
        _localctx = CleanPrimaryContext(_ctx, getState())
        try enterRule(_localctx, 42, DiffLangParser.RULE_cleanPrimary)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             setState(529)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .INTEGER:
                 try enterOuterAlt(_localctx, 1)
                 setState(491)
                 try match(DiffLangParser.Tokens.INTEGER.rawValue)

                 break

             case .FLOAT_NUMBER:
                 try enterOuterAlt(_localctx, 2)
                 setState(492)
                 try match(DiffLangParser.Tokens.FLOAT_NUMBER.rawValue)

                 break

             case .TRUE:
                 try enterOuterAlt(_localctx, 3)
                 setState(493)
                 try match(DiffLangParser.Tokens.TRUE.rawValue)

                 break

             case .FALSE:
                 try enterOuterAlt(_localctx, 4)
                 setState(494)
                 try match(DiffLangParser.Tokens.FALSE.rawValue)

                 break
             case .OPEN:fallthrough
             case .WHERE:fallthrough
             case .TRANSITION:fallthrough
             case .INVERSE:fallthrough
             case .COORDINATES:fallthrough
             case .STRING_IDENTIFIER:fallthrough
             case .IDENTIFIER:
                 try enterOuterAlt(_localctx, 5)
                 setState(495)
                 try cleanName()

                 break

             case .LBRACK:
                 try enterOuterAlt(_localctx, 6)
                 setState(496)
                 try match(DiffLangParser.Tokens.LBRACK.rawValue)
                 setState(500)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,45,_ctx)
                 while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                     if ( _alt==1 ) {
                         setState(497)
                         try match(DiffLangParser.Tokens.EOL.rawValue)


                     }
                     setState(502)
                     try _errHandler.sync(self)
                     _alt = try getInterpreter().adaptivePredict(_input,45,_ctx)
                 }
                 setState(504)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 if (((Int64(_la) & ~0x3f) == 0 && ((Int64(1) << _la) & 6473924464346080) != 0) || ((Int64((_la - 88)) & ~0x3f) == 0 && ((Int64(1) << (_la - 88)) & 491587) != 0)) {
                     setState(503)
                     try cleanElements()

                 }

                 setState(509)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(506)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(511)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(512)
                 try match(DiffLangParser.Tokens.RBRACK.rawValue)

                 break

             case .LPAREN:
                 try enterOuterAlt(_localctx, 7)
                 setState(513)
                 try match(DiffLangParser.Tokens.LPAREN.rawValue)
                 setState(517)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(514)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(519)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(520)
                 try cleanExpression()
                 setState(524)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(521)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(526)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(527)
                 try match(DiffLangParser.Tokens.RPAREN.rawValue)

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanElementsContext: ParserRuleContext {
            internal
            func cleanExpression() -> [CleanExpressionContext] {
                return getRuleContexts(CleanExpressionContext.self)
            }
            internal
            func cleanExpression(_ i: Int) -> CleanExpressionContext? {
                return getRuleContext(CleanExpressionContext.self, i)
            }
            internal
            func COMMA() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.COMMA.rawValue)
            }
            internal
            func COMMA(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, i)
            }
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanElements
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanElements(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanElements(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanElements(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanElements(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanElements() throws -> CleanElementsContext {
        var _localctx: CleanElementsContext
        _localctx = CleanElementsContext(_ctx, getState())
        try enterRule(_localctx, 44, DiffLangParser.RULE_cleanElements)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(531)
             try cleanExpression()
             setState(542)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.COMMA.rawValue) {
                 setState(532)
                 try match(DiffLangParser.Tokens.COMMA.rawValue)
                 setState(536)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.EOL.rawValue) {
                     setState(533)
                     try match(DiffLangParser.Tokens.EOL.rawValue)


                     setState(538)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(539)
                 try cleanExpression()


                 setState(544)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CleanNameContext: ParserRuleContext {
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
            internal
            func COORDINATES() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COORDINATES.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_cleanName
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCleanName(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCleanName(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCleanName(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCleanName(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func cleanName() throws -> CleanNameContext {
        var _localctx: CleanNameContext
        _localctx = CleanNameContext(_ctx, getState())
        try enterRule(_localctx, 46, DiffLangParser.RULE_cleanName)
        defer {
                try! exitRule()
        }
        do {
             setState(547)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .OPEN:fallthrough
             case .WHERE:fallthrough
             case .TRANSITION:fallthrough
             case .INVERSE:fallthrough
             case .STRING_IDENTIFIER:fallthrough
             case .IDENTIFIER:
                 try enterOuterAlt(_localctx, 1)
                 setState(545)
                 try identifier()

                 break

             case .COORDINATES:
                 try enterOuterAlt(_localctx, 2)
                 setState(546)
                 try match(DiffLangParser.Tokens.COORDINATES.rawValue)

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class GeometricDocumentContext: ParserRuleContext {
            internal
            func geometricLine() -> [GeometricLineContext] {
                return getRuleContexts(GeometricLineContext.self)
            }
            internal
            func geometricLine(_ i: Int) -> GeometricLineContext? {
                return getRuleContext(GeometricLineContext.self, i)
            }
            internal
            func EOF() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOF.rawValue, 0)
            }
            internal
            func statementSeparator() -> [StatementSeparatorContext] {
                return getRuleContexts(StatementSeparatorContext.self)
            }
            internal
            func statementSeparator(_ i: Int) -> StatementSeparatorContext? {
                return getRuleContext(StatementSeparatorContext.self, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_geometricDocument
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterGeometricDocument(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitGeometricDocument(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitGeometricDocument(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitGeometricDocument(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func geometricDocument() throws -> GeometricDocumentContext {
        var _localctx: GeometricDocumentContext
        _localctx = GeometricDocumentContext(_ctx, getState())
        try enterRule(_localctx, 48, DiffLangParser.RULE_geometricDocument)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             try enterOuterAlt(_localctx, 1)
             setState(552)
             try _errHandler.sync(self)
             _alt = try getInterpreter().adaptivePredict(_input,54,_ctx)
             while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                 if ( _alt==1 ) {
                     setState(549)
                     try statementSeparator()


                 }
                 setState(554)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,54,_ctx)
             }
             setState(555)
             try geometricLine()
             setState(565)
             try _errHandler.sync(self)
             _alt = try getInterpreter().adaptivePredict(_input,56,_ctx)
             while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                 if ( _alt==1 ) {
                     setState(557);
                     try _errHandler.sync(self)
                     _alt = 1;
                     repeat {
                         switch (_alt) {
                         case 1:
                             setState(556)
                             try statementSeparator()


                             break
                         default:
                             throw ANTLRException.recognition(e: NoViableAltException(self))
                         }
                         setState(559);
                         try _errHandler.sync(self)
                         _alt = try getInterpreter().adaptivePredict(_input,55,_ctx)
                     } while (_alt != 2 && _alt !=  ATN.INVALID_ALT_NUMBER)
                     setState(561)
                     try geometricLine()


                 }
                 setState(567)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,56,_ctx)
             }
             setState(571)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.COLON.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue) {
                 setState(568)
                 try statementSeparator()


                 setState(573)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }
             setState(574)
             try match(DiffLangParser.Tokens.EOF.rawValue)

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class GeometricLineContext: ParserRuleContext {
            internal
            func geometricDeclaration() -> GeometricDeclarationContext? {
                return getRuleContext(GeometricDeclarationContext.self, 0)
            }
            internal
            func LET() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LET.rawValue, 0)
            }
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
            internal
            func ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ASSIGN.rawValue, 0)
            }
            internal
            func expression() -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, 0)
            }
            internal
            func COLON() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COLON.rawValue, 0)
            }
            internal
            func TYPE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.TYPE.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_geometricLine
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterGeometricLine(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitGeometricLine(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitGeometricLine(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitGeometricLine(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func geometricLine() throws -> GeometricLineContext {
        var _localctx: GeometricLineContext
        _localctx = GeometricLineContext(_ctx, getState())
        try enterRule(_localctx, 50, DiffLangParser.RULE_geometricLine)
        defer {
                try! exitRule()
        }
        do {
             setState(585)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .MANIFOLD:fallthrough
             case .CHART:fallthrough
             case .POINT:fallthrough
             case .METRIC:fallthrough
             case .VECTOR:fallthrough
             case .COVECTOR:fallthrough
             case .TENSOR:fallthrough
             case .SCALAR:
                 try enterOuterAlt(_localctx, 1)
                 setState(576)
                 try geometricDeclaration()

                 break

             case .LET:
                 try enterOuterAlt(_localctx, 2)
                 setState(577)
                 try match(DiffLangParser.Tokens.LET.rawValue)
                 setState(578)
                 try identifier()
                 setState(579)
                 try match(DiffLangParser.Tokens.ASSIGN.rawValue)
                 setState(580)
                 try expression()

                 break

             case .COLON:
                 try enterOuterAlt(_localctx, 3)
                 setState(582)
                 try match(DiffLangParser.Tokens.COLON.rawValue)
                 setState(583)
                 try match(DiffLangParser.Tokens.TYPE.rawValue)
                 setState(584)
                 try expression()

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class GeometricDeclarationContext: ParserRuleContext {
            internal
            func MANIFOLD() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.MANIFOLD.rawValue, 0)
            }
            internal
            func identifier() -> [IdentifierContext] {
                return getRuleContexts(IdentifierContext.self)
            }
            internal
            func identifier(_ i: Int) -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, i)
            }
            internal
            func DIMENSION() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.DIMENSION.rawValue, 0)
            }
            internal
            func dimension() -> DimensionContext? {
                return getRuleContext(DimensionContext.self, 0)
            }
            internal
            func chartDeclaration() -> ChartDeclarationContext? {
                return getRuleContext(ChartDeclarationContext.self, 0)
            }
            internal
            func POINT() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.POINT.rawValue, 0)
            }
            internal
            func ON() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ON.rawValue, 0)
            }
            internal
            func MEMBER_OF() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.MEMBER_OF.rawValue, 0)
            }
            internal
            func METRIC() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.METRIC.rawValue, 0)
            }
            internal
            func VECTOR() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.VECTOR.rawValue, 0)
            }
            internal
            func AT() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.AT.rawValue, 0)
            }
            internal
            func COVECTOR() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COVECTOR.rawValue, 0)
            }
            internal
            func TENSOR() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.TENSOR.rawValue, 0)
            }
            internal
            func TYPE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.TYPE.rawValue, 0)
            }
            internal
            func LPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LPAREN.rawValue, 0)
            }
            internal
            func INTEGER() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.INTEGER.rawValue)
            }
            internal
            func INTEGER(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.INTEGER.rawValue, i)
            }
            internal
            func COMMA() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, 0)
            }
            internal
            func RPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RPAREN.rawValue, 0)
            }
            internal
            func SCALAR() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.SCALAR.rawValue, 0)
            }
            internal
            func FIELD() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.FIELD.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_geometricDeclaration
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterGeometricDeclaration(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitGeometricDeclaration(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitGeometricDeclaration(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitGeometricDeclaration(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func geometricDeclaration() throws -> GeometricDeclarationContext {
        var _localctx: GeometricDeclarationContext
        _localctx = GeometricDeclarationContext(_ctx, getState())
        try enterRule(_localctx, 52, DiffLangParser.RULE_geometricDeclaration)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             setState(630)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .MANIFOLD:
                 try enterOuterAlt(_localctx, 1)
                 setState(587)
                 try match(DiffLangParser.Tokens.MANIFOLD.rawValue)
                 setState(588)
                 try identifier()
                 setState(589)
                 try match(DiffLangParser.Tokens.DIMENSION.rawValue)
                 setState(590)
                 try dimension()

                 break

             case .CHART:
                 try enterOuterAlt(_localctx, 2)
                 setState(592)
                 try chartDeclaration()

                 break

             case .POINT:
                 try enterOuterAlt(_localctx, 3)
                 setState(593)
                 try match(DiffLangParser.Tokens.POINT.rawValue)
                 setState(594)
                 try identifier()
                 setState(595)
                 _la = try _input.LA(1)
                 if (!(_la == DiffLangParser.Tokens.ON.rawValue || _la == DiffLangParser.Tokens.MEMBER_OF.rawValue)) {
                 try _errHandler.recoverInline(self)
                 }
                 else {
                     _errHandler.reportMatch(self)
                     try consume()
                 }
                 setState(596)
                 try identifier()

                 break

             case .METRIC:
                 try enterOuterAlt(_localctx, 4)
                 setState(598)
                 try match(DiffLangParser.Tokens.METRIC.rawValue)
                 setState(599)
                 try identifier()
                 setState(600)
                 try match(DiffLangParser.Tokens.ON.rawValue)
                 setState(601)
                 try identifier()

                 break

             case .VECTOR:
                 try enterOuterAlt(_localctx, 5)
                 setState(603)
                 try match(DiffLangParser.Tokens.VECTOR.rawValue)
                 setState(604)
                 try identifier()
                 setState(605)
                 try match(DiffLangParser.Tokens.AT.rawValue)
                 setState(606)
                 try identifier()

                 break

             case .COVECTOR:
                 try enterOuterAlt(_localctx, 6)
                 setState(608)
                 try match(DiffLangParser.Tokens.COVECTOR.rawValue)
                 setState(609)
                 try identifier()
                 setState(610)
                 try match(DiffLangParser.Tokens.AT.rawValue)
                 setState(611)
                 try identifier()

                 break

             case .TENSOR:
                 try enterOuterAlt(_localctx, 7)
                 setState(613)
                 try match(DiffLangParser.Tokens.TENSOR.rawValue)
                 setState(614)
                 try identifier()
                 setState(615)
                 try match(DiffLangParser.Tokens.TYPE.rawValue)
                 setState(616)
                 try match(DiffLangParser.Tokens.LPAREN.rawValue)
                 setState(617)
                 try match(DiffLangParser.Tokens.INTEGER.rawValue)
                 setState(618)
                 try match(DiffLangParser.Tokens.COMMA.rawValue)
                 setState(619)
                 try match(DiffLangParser.Tokens.INTEGER.rawValue)
                 setState(620)
                 try match(DiffLangParser.Tokens.RPAREN.rawValue)
                 setState(621)
                 try match(DiffLangParser.Tokens.AT.rawValue)
                 setState(622)
                 try identifier()

                 break

             case .SCALAR:
                 try enterOuterAlt(_localctx, 8)
                 setState(624)
                 try match(DiffLangParser.Tokens.SCALAR.rawValue)
                 setState(625)
                 try match(DiffLangParser.Tokens.FIELD.rawValue)
                 setState(626)
                 try identifier()
                 setState(627)
                 try match(DiffLangParser.Tokens.ON.rawValue)
                 setState(628)
                 try identifier()

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ChartDeclarationContext: ParserRuleContext {
            internal
            func CHART() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.CHART.rawValue, 0)
            }
            internal
            func identifier() -> [IdentifierContext] {
                return getRuleContexts(IdentifierContext.self)
            }
            internal
            func identifier(_ i: Int) -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, i)
            }
            internal
            func ON() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ON.rawValue, 0)
            }
            internal
            func COORDINATES() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COORDINATES.rawValue, 0)
            }
            internal
            func LPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LPAREN.rawValue, 0)
            }
            internal
            func chartCoordinate() -> [ChartCoordinateContext] {
                return getRuleContexts(ChartCoordinateContext.self)
            }
            internal
            func chartCoordinate(_ i: Int) -> ChartCoordinateContext? {
                return getRuleContext(ChartCoordinateContext.self, i)
            }
            internal
            func RPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RPAREN.rawValue, 0)
            }
            internal
            func COMMA() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.COMMA.rawValue)
            }
            internal
            func COMMA(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_chartDeclaration
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterChartDeclaration(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitChartDeclaration(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitChartDeclaration(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitChartDeclaration(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func chartDeclaration() throws -> ChartDeclarationContext {
        var _localctx: ChartDeclarationContext
        _localctx = ChartDeclarationContext(_ctx, getState())
        try enterRule(_localctx, 54, DiffLangParser.RULE_chartDeclaration)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(632)
             try match(DiffLangParser.Tokens.CHART.rawValue)
             setState(633)
             try identifier()
             setState(634)
             try match(DiffLangParser.Tokens.ON.rawValue)
             setState(635)
             try identifier()
             setState(636)
             try match(DiffLangParser.Tokens.COORDINATES.rawValue)
             setState(637)
             try match(DiffLangParser.Tokens.LPAREN.rawValue)
             setState(638)
             try chartCoordinate()
             setState(643)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.COMMA.rawValue) {
                 setState(639)
                 try match(DiffLangParser.Tokens.COMMA.rawValue)
                 setState(640)
                 try chartCoordinate()


                 setState(645)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }
             setState(646)
             try match(DiffLangParser.Tokens.RPAREN.rawValue)

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ChartCoordinateContext: ParserRuleContext {
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
            internal
            func IN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.IN.rawValue, 0)
            }
            internal
            func LPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LPAREN.rawValue, 0)
            }
            internal
            func coordinateBound() -> [CoordinateBoundContext] {
                return getRuleContexts(CoordinateBoundContext.self)
            }
            internal
            func coordinateBound(_ i: Int) -> CoordinateBoundContext? {
                return getRuleContext(CoordinateBoundContext.self, i)
            }
            internal
            func COMMA() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, 0)
            }
            internal
            func RPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RPAREN.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_chartCoordinate
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterChartCoordinate(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitChartCoordinate(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitChartCoordinate(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitChartCoordinate(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func chartCoordinate() throws -> ChartCoordinateContext {
        var _localctx: ChartCoordinateContext
        _localctx = ChartCoordinateContext(_ctx, getState())
        try enterRule(_localctx, 56, DiffLangParser.RULE_chartCoordinate)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(648)
             try identifier()
             setState(656)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (_la == DiffLangParser.Tokens.IN.rawValue) {
                 setState(649)
                 try match(DiffLangParser.Tokens.IN.rawValue)
                 setState(650)
                 try match(DiffLangParser.Tokens.LPAREN.rawValue)
                 setState(651)
                 try coordinateBound()
                 setState(652)
                 try match(DiffLangParser.Tokens.COMMA.rawValue)
                 setState(653)
                 try coordinateBound()
                 setState(654)
                 try match(DiffLangParser.Tokens.RPAREN.rawValue)

             }


        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CoordinateBoundContext: ParserRuleContext {
            internal
            func INFINITY() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.INFINITY.rawValue, 0)
            }
            internal
            func PLUS() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.PLUS.rawValue, 0)
            }
            internal
            func MINUS() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.MINUS.rawValue, 0)
            }
            internal
            func cleanAdditive() -> CleanAdditiveContext? {
                return getRuleContext(CleanAdditiveContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_coordinateBound
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCoordinateBound(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCoordinateBound(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCoordinateBound(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCoordinateBound(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func coordinateBound() throws -> CoordinateBoundContext {
        var _localctx: CoordinateBoundContext
        _localctx = CoordinateBoundContext(_ctx, getState())
        try enterRule(_localctx, 58, DiffLangParser.RULE_coordinateBound)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             setState(663)
             try _errHandler.sync(self)
             switch(try getInterpreter().adaptivePredict(_input,63, _ctx)) {
             case 1:
                 try enterOuterAlt(_localctx, 1)
                 setState(659)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 if (_la == DiffLangParser.Tokens.PLUS.rawValue || _la == DiffLangParser.Tokens.MINUS.rawValue) {
                     setState(658)
                     _la = try _input.LA(1)
                     if (!(_la == DiffLangParser.Tokens.PLUS.rawValue || _la == DiffLangParser.Tokens.MINUS.rawValue)) {
                     try _errHandler.recoverInline(self)
                     }
                     else {
                         _errHandler.reportMatch(self)
                         try consume()
                     }

                 }

                 setState(661)
                 try match(DiffLangParser.Tokens.INFINITY.rawValue)

                 break
             case 2:
                 try enterOuterAlt(_localctx, 2)
                 setState(662)
                 try cleanAdditive()

                 break
             default: break
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class DimensionContext: ParserRuleContext {
            internal
            func INTEGER() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.INTEGER.rawValue, 0)
            }
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_dimension
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterDimension(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitDimension(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitDimension(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitDimension(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func dimension() throws -> DimensionContext {
        var _localctx: DimensionContext
        _localctx = DimensionContext(_ctx, getState())
        try enterRule(_localctx, 60, DiffLangParser.RULE_dimension)
        defer {
                try! exitRule()
        }
        do {
             setState(667)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .INTEGER:
                 try enterOuterAlt(_localctx, 1)
                 setState(665)
                 try match(DiffLangParser.Tokens.INTEGER.rawValue)

                 break
             case .OPEN:fallthrough
             case .WHERE:fallthrough
             case .TRANSITION:fallthrough
             case .INVERSE:fallthrough
             case .STRING_IDENTIFIER:fallthrough
             case .IDENTIFIER:
                 try enterOuterAlt(_localctx, 2)
                 setState(666)
                 try identifier()

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ExpressionUnitContext: ParserRuleContext {
            internal
            func expression() -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, 0)
            }
            internal
            func EOF() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOF.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_expressionUnit
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterExpressionUnit(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitExpressionUnit(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitExpressionUnit(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitExpressionUnit(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func expressionUnit() throws -> ExpressionUnitContext {
        var _localctx: ExpressionUnitContext
        _localctx = ExpressionUnitContext(_ctx, getState())
        try enterRule(_localctx, 62, DiffLangParser.RULE_expressionUnit)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(669)
             try expression()
             setState(670)
             try match(DiffLangParser.Tokens.EOF.rawValue)

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CompilationUnitContext: ParserRuleContext {
            internal
            func moduleDefinition() -> [ModuleDefinitionContext] {
                return getRuleContexts(ModuleDefinitionContext.self)
            }
            internal
            func moduleDefinition(_ i: Int) -> ModuleDefinitionContext? {
                return getRuleContext(ModuleDefinitionContext.self, i)
            }
            internal
            func EOF() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOF.rawValue, 0)
            }
            internal
            func statementSeparator() -> [StatementSeparatorContext] {
                return getRuleContexts(StatementSeparatorContext.self)
            }
            internal
            func statementSeparator(_ i: Int) -> StatementSeparatorContext? {
                return getRuleContext(StatementSeparatorContext.self, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_compilationUnit
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCompilationUnit(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCompilationUnit(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCompilationUnit(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCompilationUnit(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func compilationUnit() throws -> CompilationUnitContext {
        var _localctx: CompilationUnitContext
        _localctx = CompilationUnitContext(_ctx, getState())
        try enterRule(_localctx, 64, DiffLangParser.RULE_compilationUnit)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             try enterOuterAlt(_localctx, 1)
             setState(675)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.COLON.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue) {
                 setState(672)
                 try statementSeparator()


                 setState(677)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }
             setState(678)
             try moduleDefinition()
             setState(688)
             try _errHandler.sync(self)
             _alt = try getInterpreter().adaptivePredict(_input,67,_ctx)
             while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                 if ( _alt==1 ) {
                     setState(680)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                     repeat {
                         setState(679)
                         try statementSeparator()


                         setState(682);
                         try _errHandler.sync(self)
                         _la = try _input.LA(1)
                     } while (_la == DiffLangParser.Tokens.COLON.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue)
                     setState(684)
                     try moduleDefinition()


                 }
                 setState(690)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,67,_ctx)
             }
             setState(694)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.COLON.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue) {
                 setState(691)
                 try statementSeparator()


                 setState(696)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }
             setState(697)
             try match(DiffLangParser.Tokens.EOF.rawValue)

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ModuleDefinitionContext: ParserRuleContext {
            internal
            func programDefinition() -> ProgramDefinitionContext? {
                return getRuleContext(ProgramDefinitionContext.self, 0)
            }
            internal
            func subroutineDefinition() -> SubroutineDefinitionContext? {
                return getRuleContext(SubroutineDefinitionContext.self, 0)
            }
            internal
            func functionDefinition() -> FunctionDefinitionContext? {
                return getRuleContext(FunctionDefinitionContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_moduleDefinition
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterModuleDefinition(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitModuleDefinition(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitModuleDefinition(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitModuleDefinition(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func moduleDefinition() throws -> ModuleDefinitionContext {
        var _localctx: ModuleDefinitionContext
        _localctx = ModuleDefinitionContext(_ctx, getState())
        try enterRule(_localctx, 66, DiffLangParser.RULE_moduleDefinition)
        defer {
                try! exitRule()
        }
        do {
             setState(702)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .PROGRAM:
                 try enterOuterAlt(_localctx, 1)
                 setState(699)
                 try programDefinition()

                 break

             case .SUB:
                 try enterOuterAlt(_localctx, 2)
                 setState(700)
                 try subroutineDefinition()

                 break

             case .FUNCTION:
                 try enterOuterAlt(_localctx, 3)
                 setState(701)
                 try functionDefinition()

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ProgramDefinitionContext: ParserRuleContext {
            internal
            func PROGRAM() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.PROGRAM.rawValue, 0)
            }
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
            internal
            func moduleBody() -> ModuleBodyContext? {
                return getRuleContext(ModuleBodyContext.self, 0)
            }
            internal
            func parameters() -> ParametersContext? {
                return getRuleContext(ParametersContext.self, 0)
            }
            internal
            func statementSeparator() -> [StatementSeparatorContext] {
                return getRuleContexts(StatementSeparatorContext.self)
            }
            internal
            func statementSeparator(_ i: Int) -> StatementSeparatorContext? {
                return getRuleContext(StatementSeparatorContext.self, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_programDefinition
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterProgramDefinition(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitProgramDefinition(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitProgramDefinition(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitProgramDefinition(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func programDefinition() throws -> ProgramDefinitionContext {
        var _localctx: ProgramDefinitionContext
        _localctx = ProgramDefinitionContext(_ctx, getState())
        try enterRule(_localctx, 68, DiffLangParser.RULE_programDefinition)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             try enterOuterAlt(_localctx, 1)
             setState(704)
             try match(DiffLangParser.Tokens.PROGRAM.rawValue)
             setState(705)
             try identifier()
             setState(707)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (_la == DiffLangParser.Tokens.LPAREN.rawValue) {
                 setState(706)
                 try parameters()

             }

             setState(712)
             try _errHandler.sync(self)
             _alt = try getInterpreter().adaptivePredict(_input,71,_ctx)
             while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                 if ( _alt==1 ) {
                     setState(709)
                     try statementSeparator()


                 }
                 setState(714)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,71,_ctx)
             }
             setState(715)
             try moduleBody()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class SubroutineDefinitionContext: ParserRuleContext {
            internal
            func SUB() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.SUB.rawValue, 0)
            }
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
            internal
            func moduleBody() -> ModuleBodyContext? {
                return getRuleContext(ModuleBodyContext.self, 0)
            }
            internal
            func parameters() -> ParametersContext? {
                return getRuleContext(ParametersContext.self, 0)
            }
            internal
            func statementSeparator() -> [StatementSeparatorContext] {
                return getRuleContexts(StatementSeparatorContext.self)
            }
            internal
            func statementSeparator(_ i: Int) -> StatementSeparatorContext? {
                return getRuleContext(StatementSeparatorContext.self, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_subroutineDefinition
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterSubroutineDefinition(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitSubroutineDefinition(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitSubroutineDefinition(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitSubroutineDefinition(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func subroutineDefinition() throws -> SubroutineDefinitionContext {
        var _localctx: SubroutineDefinitionContext
        _localctx = SubroutineDefinitionContext(_ctx, getState())
        try enterRule(_localctx, 70, DiffLangParser.RULE_subroutineDefinition)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             try enterOuterAlt(_localctx, 1)
             setState(717)
             try match(DiffLangParser.Tokens.SUB.rawValue)
             setState(718)
             try identifier()
             setState(720)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (_la == DiffLangParser.Tokens.LPAREN.rawValue) {
                 setState(719)
                 try parameters()

             }

             setState(725)
             try _errHandler.sync(self)
             _alt = try getInterpreter().adaptivePredict(_input,73,_ctx)
             while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                 if ( _alt==1 ) {
                     setState(722)
                     try statementSeparator()


                 }
                 setState(727)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,73,_ctx)
             }
             setState(728)
             try moduleBody()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class FunctionDefinitionContext: ParserRuleContext {
            internal
            func FUNCTION() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.FUNCTION.rawValue, 0)
            }
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
            internal
            func moduleBody() -> ModuleBodyContext? {
                return getRuleContext(ModuleBodyContext.self, 0)
            }
            internal
            func parameters() -> ParametersContext? {
                return getRuleContext(ParametersContext.self, 0)
            }
            internal
            func statementSeparator() -> [StatementSeparatorContext] {
                return getRuleContexts(StatementSeparatorContext.self)
            }
            internal
            func statementSeparator(_ i: Int) -> StatementSeparatorContext? {
                return getRuleContext(StatementSeparatorContext.self, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_functionDefinition
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterFunctionDefinition(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitFunctionDefinition(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitFunctionDefinition(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitFunctionDefinition(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func functionDefinition() throws -> FunctionDefinitionContext {
        var _localctx: FunctionDefinitionContext
        _localctx = FunctionDefinitionContext(_ctx, getState())
        try enterRule(_localctx, 72, DiffLangParser.RULE_functionDefinition)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             try enterOuterAlt(_localctx, 1)
             setState(730)
             try match(DiffLangParser.Tokens.FUNCTION.rawValue)
             setState(731)
             try identifier()
             setState(733)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (_la == DiffLangParser.Tokens.LPAREN.rawValue) {
                 setState(732)
                 try parameters()

             }

             setState(738)
             try _errHandler.sync(self)
             _alt = try getInterpreter().adaptivePredict(_input,75,_ctx)
             while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                 if ( _alt==1 ) {
                     setState(735)
                     try statementSeparator()


                 }
                 setState(740)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,75,_ctx)
             }
             setState(741)
             try moduleBody()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ParametersContext: ParserRuleContext {
            internal
            func LPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LPAREN.rawValue, 0)
            }
            internal
            func parameter() -> [ParameterContext] {
                return getRuleContexts(ParameterContext.self)
            }
            internal
            func parameter(_ i: Int) -> ParameterContext? {
                return getRuleContext(ParameterContext.self, i)
            }
            internal
            func RPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RPAREN.rawValue, 0)
            }
            internal
            func COMMA() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.COMMA.rawValue)
            }
            internal
            func COMMA(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_parameters
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterParameters(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitParameters(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitParameters(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitParameters(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func parameters() throws -> ParametersContext {
        var _localctx: ParametersContext
        _localctx = ParametersContext(_ctx, getState())
        try enterRule(_localctx, 74, DiffLangParser.RULE_parameters)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(743)
             try match(DiffLangParser.Tokens.LPAREN.rawValue)
             setState(744)
             try parameter()
             setState(749)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.COMMA.rawValue) {
                 setState(745)
                 try match(DiffLangParser.Tokens.COMMA.rawValue)
                 setState(746)
                 try parameter()


                 setState(751)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }
             setState(752)
             try match(DiffLangParser.Tokens.RPAREN.rawValue)

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ParameterContext: ParserRuleContext {
            internal
            func variableReference() -> VariableReferenceContext? {
                return getRuleContext(VariableReferenceContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_parameter
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterParameter(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitParameter(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitParameter(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitParameter(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func parameter() throws -> ParameterContext {
        var _localctx: ParameterContext
        _localctx = ParameterContext(_ctx, getState())
        try enterRule(_localctx, 76, DiffLangParser.RULE_parameter)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(754)
             try variableReference()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ModuleBodyContext: ParserRuleContext {
            internal
            func statement() -> [StatementContext] {
                return getRuleContexts(StatementContext.self)
            }
            internal
            func statement(_ i: Int) -> StatementContext? {
                return getRuleContext(StatementContext.self, i)
            }
            internal
            func statementSeparator() -> [StatementSeparatorContext] {
                return getRuleContexts(StatementSeparatorContext.self)
            }
            internal
            func statementSeparator(_ i: Int) -> StatementSeparatorContext? {
                return getRuleContext(StatementSeparatorContext.self, i)
            }
            internal
            func moduleEnd() -> ModuleEndContext? {
                return getRuleContext(ModuleEndContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_moduleBody
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterModuleBody(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitModuleBody(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitModuleBody(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitModuleBody(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func moduleBody() throws -> ModuleBodyContext {
        var _localctx: ModuleBodyContext
        _localctx = ModuleBodyContext(_ctx, getState())
        try enterRule(_localctx, 78, DiffLangParser.RULE_moduleBody)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             try enterOuterAlt(_localctx, 1)
             setState(765)
             try _errHandler.sync(self)
             _alt = try getInterpreter().adaptivePredict(_input,78,_ctx)
             while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                 if ( _alt==1 ) {
                     setState(759)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                     while (_la == DiffLangParser.Tokens.COLON.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue) {
                         setState(756)
                         try statementSeparator()


                         setState(761)
                         try _errHandler.sync(self)
                         _la = try _input.LA(1)
                     }
                     setState(762)
                     try statement()


                 }
                 setState(767)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,78,_ctx)
             }
             setState(771)
             try _errHandler.sync(self)
             _alt = try getInterpreter().adaptivePredict(_input,79,_ctx)
             while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                 if ( _alt==1 ) {
                     setState(768)
                     try statementSeparator()


                 }
                 setState(773)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,79,_ctx)
             }
             setState(775)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (_la == DiffLangParser.Tokens.END.rawValue) {
                 setState(774)
                 try moduleEnd()

             }


        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ModuleEndContext: ParserRuleContext {
            internal
            func END() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.END.rawValue, 0)
            }
            internal
            func PROGRAM() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.PROGRAM.rawValue, 0)
            }
            internal
            func SUB() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.SUB.rawValue, 0)
            }
            internal
            func FUNCTION() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.FUNCTION.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_moduleEnd
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterModuleEnd(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitModuleEnd(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitModuleEnd(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitModuleEnd(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func moduleEnd() throws -> ModuleEndContext {
        var _localctx: ModuleEndContext
        _localctx = ModuleEndContext(_ctx, getState())
        try enterRule(_localctx, 80, DiffLangParser.RULE_moduleEnd)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(777)
             try match(DiffLangParser.Tokens.END.rawValue)
             setState(779)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (((Int64(_la) & ~0x3f) == 0 && ((Int64(1) << _la) & 234881024) != 0)) {
                 setState(778)
                 _la = try _input.LA(1)
                 if (!(((Int64(_la) & ~0x3f) == 0 && ((Int64(1) << _la) & 234881024) != 0))) {
                 try _errHandler.recoverInline(self)
                 }
                 else {
                     _errHandler.reportMatch(self)
                     try consume()
                 }

             }


        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class StatementContext: ParserRuleContext {
            internal
            func bindingDeclaration() -> BindingDeclarationContext? {
                return getRuleContext(BindingDeclarationContext.self, 0)
            }
            internal
            func assignmentStatement() -> AssignmentStatementContext? {
                return getRuleContext(AssignmentStatementContext.self, 0)
            }
            internal
            func printStatement() -> PrintStatementContext? {
                return getRuleContext(PrintStatementContext.self, 0)
            }
            internal
            func ifStatement() -> IfStatementContext? {
                return getRuleContext(IfStatementContext.self, 0)
            }
            internal
            func forStatement() -> ForStatementContext? {
                return getRuleContext(ForStatementContext.self, 0)
            }
            internal
            func whileStatement() -> WhileStatementContext? {
                return getRuleContext(WhileStatementContext.self, 0)
            }
            internal
            func gotoStatement() -> GotoStatementContext? {
                return getRuleContext(GotoStatementContext.self, 0)
            }
            internal
            func gosubStatement() -> GosubStatementContext? {
                return getRuleContext(GosubStatementContext.self, 0)
            }
            internal
            func returnStatement() -> ReturnStatementContext? {
                return getRuleContext(ReturnStatementContext.self, 0)
            }
            internal
            func callStatement() -> CallStatementContext? {
                return getRuleContext(CallStatementContext.self, 0)
            }
            internal
            func inputStatement() -> InputStatementContext? {
                return getRuleContext(InputStatementContext.self, 0)
            }
            internal
            func readStatement() -> ReadStatementContext? {
                return getRuleContext(ReadStatementContext.self, 0)
            }
            internal
            func dataStatement() -> DataStatementContext? {
                return getRuleContext(DataStatementContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_statement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func statement() throws -> StatementContext {
        var _localctx: StatementContext
        _localctx = StatementContext(_ctx, getState())
        try enterRule(_localctx, 82, DiffLangParser.RULE_statement)
        defer {
                try! exitRule()
        }
        do {
             setState(794)
             try _errHandler.sync(self)
             switch(try getInterpreter().adaptivePredict(_input,82, _ctx)) {
             case 1:
                 try enterOuterAlt(_localctx, 1)
                 setState(781)
                 try bindingDeclaration()

                 break
             case 2:
                 try enterOuterAlt(_localctx, 2)
                 setState(782)
                 try assignmentStatement()

                 break
             case 3:
                 try enterOuterAlt(_localctx, 3)
                 setState(783)
                 try printStatement()

                 break
             case 4:
                 try enterOuterAlt(_localctx, 4)
                 setState(784)
                 try ifStatement()

                 break
             case 5:
                 try enterOuterAlt(_localctx, 5)
                 setState(785)
                 try forStatement()

                 break
             case 6:
                 try enterOuterAlt(_localctx, 6)
                 setState(786)
                 try whileStatement()

                 break
             case 7:
                 try enterOuterAlt(_localctx, 7)
                 setState(787)
                 try gotoStatement()

                 break
             case 8:
                 try enterOuterAlt(_localctx, 8)
                 setState(788)
                 try gosubStatement()

                 break
             case 9:
                 try enterOuterAlt(_localctx, 9)
                 setState(789)
                 try returnStatement()

                 break
             case 10:
                 try enterOuterAlt(_localctx, 10)
                 setState(790)
                 try callStatement()

                 break
             case 11:
                 try enterOuterAlt(_localctx, 11)
                 setState(791)
                 try inputStatement()

                 break
             case 12:
                 try enterOuterAlt(_localctx, 12)
                 setState(792)
                 try readStatement()

                 break
             case 13:
                 try enterOuterAlt(_localctx, 13)
                 setState(793)
                 try dataStatement()

                 break
             default: break
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class BindingDeclarationContext: ParserRuleContext {
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
            internal
            func ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ASSIGN.rawValue, 0)
            }
            internal
            func expression() -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, 0)
            }
            internal
            func LET() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LET.rawValue, 0)
            }
            internal
            func VAR() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.VAR.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_bindingDeclaration
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterBindingDeclaration(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitBindingDeclaration(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitBindingDeclaration(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitBindingDeclaration(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func bindingDeclaration() throws -> BindingDeclarationContext {
        var _localctx: BindingDeclarationContext
        _localctx = BindingDeclarationContext(_ctx, getState())
        try enterRule(_localctx, 84, DiffLangParser.RULE_bindingDeclaration)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(796)
             _la = try _input.LA(1)
             if (!(_la == DiffLangParser.Tokens.LET.rawValue || _la == DiffLangParser.Tokens.VAR.rawValue)) {
             try _errHandler.recoverInline(self)
             }
             else {
                 _errHandler.reportMatch(self)
                 try consume()
             }
             setState(797)
             try identifier()
             setState(798)
             try match(DiffLangParser.Tokens.ASSIGN.rawValue)
             setState(799)
             try expression()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class AssignmentStatementContext: ParserRuleContext {
            internal
            func lvalue() -> LvalueContext? {
                return getRuleContext(LvalueContext.self, 0)
            }
            internal
            func assignmentOperator() -> AssignmentOperatorContext? {
                return getRuleContext(AssignmentOperatorContext.self, 0)
            }
            internal
            func expression() -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_assignmentStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterAssignmentStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitAssignmentStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitAssignmentStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitAssignmentStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func assignmentStatement() throws -> AssignmentStatementContext {
        var _localctx: AssignmentStatementContext
        _localctx = AssignmentStatementContext(_ctx, getState())
        try enterRule(_localctx, 86, DiffLangParser.RULE_assignmentStatement)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(801)
             try lvalue()
             setState(802)
             try assignmentOperator()
             setState(803)
             try expression()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class LvalueContext: ParserRuleContext {
            internal
            func variableReference() -> VariableReferenceContext? {
                return getRuleContext(VariableReferenceContext.self, 0)
            }
            internal
            func arrayIndices() -> ArrayIndicesContext? {
                return getRuleContext(ArrayIndicesContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_lvalue
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterLvalue(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitLvalue(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitLvalue(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitLvalue(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func lvalue() throws -> LvalueContext {
        var _localctx: LvalueContext
        _localctx = LvalueContext(_ctx, getState())
        try enterRule(_localctx, 88, DiffLangParser.RULE_lvalue)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(805)
             try variableReference()
             setState(807)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (_la == DiffLangParser.Tokens.LBRACK.rawValue) {
                 setState(806)
                 try arrayIndices()

             }


        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class AssignmentOperatorContext: ParserRuleContext {
            internal
            func ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ASSIGN.rawValue, 0)
            }
            internal
            func PLUS_ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.PLUS_ASSIGN.rawValue, 0)
            }
            internal
            func MINUS_ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.MINUS_ASSIGN.rawValue, 0)
            }
            internal
            func MUL_ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.MUL_ASSIGN.rawValue, 0)
            }
            internal
            func BIT_AND_ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.BIT_AND_ASSIGN.rawValue, 0)
            }
            internal
            func BIT_OR_ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.BIT_OR_ASSIGN.rawValue, 0)
            }
            internal
            func BIT_XOR_ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.BIT_XOR_ASSIGN.rawValue, 0)
            }
            internal
            func LSHIFT_ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LSHIFT_ASSIGN.rawValue, 0)
            }
            internal
            func RSHIFT_ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RSHIFT_ASSIGN.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_assignmentOperator
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterAssignmentOperator(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitAssignmentOperator(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitAssignmentOperator(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitAssignmentOperator(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func assignmentOperator() throws -> AssignmentOperatorContext {
        var _localctx: AssignmentOperatorContext
        _localctx = AssignmentOperatorContext(_ctx, getState())
        try enterRule(_localctx, 90, DiffLangParser.RULE_assignmentOperator)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(809)
             _la = try _input.LA(1)
             if (!(((Int64((_la - 60)) & ~0x3f) == 0 && ((Int64(1) << (_la - 60)) & 511) != 0))) {
             try _errHandler.recoverInline(self)
             }
             else {
                 _errHandler.reportMatch(self)
                 try consume()
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class PrintStatementContext: ParserRuleContext {
            internal
            func PRINT() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.PRINT.rawValue, 0)
            }
            internal
            func printItem() -> [PrintItemContext] {
                return getRuleContexts(PrintItemContext.self)
            }
            internal
            func printItem(_ i: Int) -> PrintItemContext? {
                return getRuleContext(PrintItemContext.self, i)
            }
            internal
            func printSeparator() -> [PrintSeparatorContext] {
                return getRuleContexts(PrintSeparatorContext.self)
            }
            internal
            func printSeparator(_ i: Int) -> PrintSeparatorContext? {
                return getRuleContext(PrintSeparatorContext.self, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_printStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterPrintStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitPrintStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitPrintStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitPrintStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func printStatement() throws -> PrintStatementContext {
        var _localctx: PrintStatementContext
        _localctx = PrintStatementContext(_ctx, getState())
        try enterRule(_localctx, 92, DiffLangParser.RULE_printStatement)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             try enterOuterAlt(_localctx, 1)
             setState(811)
             try match(DiffLangParser.Tokens.PRINT.rawValue)
             setState(812)
             try printItem()
             setState(818)
             try _errHandler.sync(self)
             _alt = try getInterpreter().adaptivePredict(_input,84,_ctx)
             while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                 if ( _alt==1 ) {
                     setState(813)
                     try printSeparator()
                     setState(814)
                     try printItem()


                 }
                 setState(820)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,84,_ctx)
             }
             setState(822)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (_la == DiffLangParser.Tokens.COMMA.rawValue || _la == DiffLangParser.Tokens.SEMI.rawValue) {
                 setState(821)
                 try printSeparator()

             }


        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class PrintItemContext: ParserRuleContext {
            internal
            func expression() -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, 0)
            }
            internal
            func TAB() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.TAB.rawValue, 0)
            }
            internal
            func LPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LPAREN.rawValue, 0)
            }
            internal
            func RPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RPAREN.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_printItem
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterPrintItem(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitPrintItem(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitPrintItem(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitPrintItem(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func printItem() throws -> PrintItemContext {
        var _localctx: PrintItemContext
        _localctx = PrintItemContext(_ctx, getState())
        try enterRule(_localctx, 94, DiffLangParser.RULE_printItem)
        defer {
                try! exitRule()
        }
        do {
             setState(830)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .OPEN:fallthrough
             case .WHERE:fallthrough
             case .TRANSITION:fallthrough
             case .INVERSE:fallthrough
             case .TRUE:fallthrough
             case .FALSE:fallthrough
             case .LPAREN:fallthrough
             case .LBRACE:fallthrough
             case .INC:fallthrough
             case .DEC:fallthrough
             case .NABLA:fallthrough
             case .FLAT:fallthrough
             case .SHARP:fallthrough
             case .PLUS:fallthrough
             case .MINUS:fallthrough
             case .BANG:fallthrough
             case .BAR_HASH:fallthrough
             case .STRING:fallthrough
             case .HEX_NUMBER:fallthrough
             case .FLOAT_NUMBER:fallthrough
             case .INTEGER:fallthrough
             case .STRING_IDENTIFIER:fallthrough
             case .IDENTIFIER:
                 try enterOuterAlt(_localctx, 1)
                 setState(824)
                 try expression()

                 break

             case .TAB:
                 try enterOuterAlt(_localctx, 2)
                 setState(825)
                 try match(DiffLangParser.Tokens.TAB.rawValue)
                 setState(826)
                 try match(DiffLangParser.Tokens.LPAREN.rawValue)
                 setState(827)
                 try expression()
                 setState(828)
                 try match(DiffLangParser.Tokens.RPAREN.rawValue)

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class PrintSeparatorContext: ParserRuleContext {
            internal
            func COMMA() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, 0)
            }
            internal
            func SEMI() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.SEMI.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_printSeparator
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterPrintSeparator(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitPrintSeparator(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitPrintSeparator(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitPrintSeparator(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func printSeparator() throws -> PrintSeparatorContext {
        var _localctx: PrintSeparatorContext
        _localctx = PrintSeparatorContext(_ctx, getState())
        try enterRule(_localctx, 96, DiffLangParser.RULE_printSeparator)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(832)
             _la = try _input.LA(1)
             if (!(_la == DiffLangParser.Tokens.COMMA.rawValue || _la == DiffLangParser.Tokens.SEMI.rawValue)) {
             try _errHandler.recoverInline(self)
             }
             else {
                 _errHandler.reportMatch(self)
                 try consume()
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class IfStatementContext: ParserRuleContext {
            internal
            func IF() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.IF.rawValue, 0)
            }
            internal
            func expression() -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, 0)
            }
            internal
            func THEN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.THEN.rawValue, 0)
            }
            internal
            func inlineOrBlockStatement() -> [InlineOrBlockStatementContext] {
                return getRuleContexts(InlineOrBlockStatementContext.self)
            }
            internal
            func inlineOrBlockStatement(_ i: Int) -> InlineOrBlockStatementContext? {
                return getRuleContext(InlineOrBlockStatementContext.self, i)
            }
            internal
            func ELSE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ELSE.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_ifStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterIfStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitIfStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitIfStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitIfStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func ifStatement() throws -> IfStatementContext {
        var _localctx: IfStatementContext
        _localctx = IfStatementContext(_ctx, getState())
        try enterRule(_localctx, 98, DiffLangParser.RULE_ifStatement)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(834)
             try match(DiffLangParser.Tokens.IF.rawValue)
             setState(835)
             try expression()
             setState(836)
             try match(DiffLangParser.Tokens.THEN.rawValue)
             setState(837)
             try inlineOrBlockStatement()
             setState(840)
             try _errHandler.sync(self)
             switch (try getInterpreter().adaptivePredict(_input,87,_ctx)) {
             case 1:
                 setState(838)
                 try match(DiffLangParser.Tokens.ELSE.rawValue)
                 setState(839)
                 try inlineOrBlockStatement()

                 break
             default: break
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class InlineOrBlockStatementContext: ParserRuleContext {
            internal
            func statement() -> [StatementContext] {
                return getRuleContexts(StatementContext.self)
            }
            internal
            func statement(_ i: Int) -> StatementContext? {
                return getRuleContext(StatementContext.self, i)
            }
            internal
            func statementSeparator() -> [StatementSeparatorContext] {
                return getRuleContexts(StatementSeparatorContext.self)
            }
            internal
            func statementSeparator(_ i: Int) -> StatementSeparatorContext? {
                return getRuleContext(StatementSeparatorContext.self, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_inlineOrBlockStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterInlineOrBlockStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitInlineOrBlockStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitInlineOrBlockStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitInlineOrBlockStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func inlineOrBlockStatement() throws -> InlineOrBlockStatementContext {
        var _localctx: InlineOrBlockStatementContext
        _localctx = InlineOrBlockStatementContext(_ctx, getState())
        try enterRule(_localctx, 100, DiffLangParser.RULE_inlineOrBlockStatement)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             setState(861)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .OPEN:fallthrough
             case .WHERE:fallthrough
             case .TRANSITION:fallthrough
             case .INVERSE:fallthrough
             case .LET:fallthrough
             case .VAR:fallthrough
             case .IF:fallthrough
             case .FOR:fallthrough
             case .WHILE:fallthrough
             case .DO:fallthrough
             case .GOTO:fallthrough
             case .GOSUB:fallthrough
             case .RETURN:fallthrough
             case .PRINT:fallthrough
             case .INPUT:fallthrough
             case .READ:fallthrough
             case .DATA:fallthrough
             case .STRING_IDENTIFIER:fallthrough
             case .IDENTIFIER:
                 try enterOuterAlt(_localctx, 1)
                 setState(842)
                 try statement()

                 break
             case .COLON:fallthrough
             case .EOL:
                 try enterOuterAlt(_localctx, 2)
                 setState(844)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 repeat {
                     setState(843)
                     try statementSeparator()


                     setState(846);
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 } while (_la == DiffLangParser.Tokens.COLON.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue)
                 setState(848)
                 try statement()
                 setState(858)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,90,_ctx)
                 while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                     if ( _alt==1 ) {
                         setState(850)
                         try _errHandler.sync(self)
                         _la = try _input.LA(1)
                         repeat {
                             setState(849)
                             try statementSeparator()


                             setState(852);
                             try _errHandler.sync(self)
                             _la = try _input.LA(1)
                         } while (_la == DiffLangParser.Tokens.COLON.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue)
                         setState(854)
                         try statement()


                     }
                     setState(860)
                     try _errHandler.sync(self)
                     _alt = try getInterpreter().adaptivePredict(_input,90,_ctx)
                 }

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ForStatementContext: ParserRuleContext {
            internal
            func FOR() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.FOR.rawValue, 0)
            }
            internal
            func variableReference() -> [VariableReferenceContext] {
                return getRuleContexts(VariableReferenceContext.self)
            }
            internal
            func variableReference(_ i: Int) -> VariableReferenceContext? {
                return getRuleContext(VariableReferenceContext.self, i)
            }
            internal
            func ASSIGN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ASSIGN.rawValue, 0)
            }
            internal
            func expression() -> [ExpressionContext] {
                return getRuleContexts(ExpressionContext.self)
            }
            internal
            func expression(_ i: Int) -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, i)
            }
            internal
            func TO() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.TO.rawValue, 0)
            }
            internal
            func NEXT() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.NEXT.rawValue, 0)
            }
            internal
            func STEP() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.STEP.rawValue, 0)
            }
            internal
            func statementSeparator() -> [StatementSeparatorContext] {
                return getRuleContexts(StatementSeparatorContext.self)
            }
            internal
            func statementSeparator(_ i: Int) -> StatementSeparatorContext? {
                return getRuleContext(StatementSeparatorContext.self, i)
            }
            internal
            func statement() -> [StatementContext] {
                return getRuleContexts(StatementContext.self)
            }
            internal
            func statement(_ i: Int) -> StatementContext? {
                return getRuleContext(StatementContext.self, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_forStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterForStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitForStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitForStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitForStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func forStatement() throws -> ForStatementContext {
        var _localctx: ForStatementContext
        _localctx = ForStatementContext(_ctx, getState())
        try enterRule(_localctx, 102, DiffLangParser.RULE_forStatement)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(863)
             try match(DiffLangParser.Tokens.FOR.rawValue)
             setState(864)
             try variableReference()
             setState(865)
             try match(DiffLangParser.Tokens.ASSIGN.rawValue)
             setState(866)
             try expression()
             setState(867)
             try match(DiffLangParser.Tokens.TO.rawValue)
             setState(868)
             try expression()
             setState(871)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (_la == DiffLangParser.Tokens.STEP.rawValue) {
                 setState(869)
                 try match(DiffLangParser.Tokens.STEP.rawValue)
                 setState(870)
                 try expression()

             }

             setState(874)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             repeat {
                 setState(873)
                 try statementSeparator()


                 setState(876);
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             } while (_la == DiffLangParser.Tokens.COLON.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue)
             setState(886)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (((Int64(_la) & ~0x3f) == 0 && ((Int64(1) << _la) & 70030003798496) != 0) || _la == DiffLangParser.Tokens.STRING_IDENTIFIER.rawValue || _la == DiffLangParser.Tokens.IDENTIFIER.rawValue) {
                 setState(878)
                 try statement()
                 setState(880)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 repeat {
                     setState(879)
                     try statementSeparator()


                     setState(882);
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 } while (_la == DiffLangParser.Tokens.COLON.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue)


                 setState(888)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }
             setState(889)
             try match(DiffLangParser.Tokens.NEXT.rawValue)
             setState(891)
             try _errHandler.sync(self)
             switch (try getInterpreter().adaptivePredict(_input,96,_ctx)) {
             case 1:
                 setState(890)
                 try variableReference()

                 break
             default: break
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class WhileStatementContext: ParserRuleContext {
            internal
            func WHILE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.WHILE.rawValue, 0)
            }
            internal
            func expression() -> [ExpressionContext] {
                return getRuleContexts(ExpressionContext.self)
            }
            internal
            func expression(_ i: Int) -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, i)
            }
            internal
            func statementSeparator() -> [StatementSeparatorContext] {
                return getRuleContexts(StatementSeparatorContext.self)
            }
            internal
            func statementSeparator(_ i: Int) -> StatementSeparatorContext? {
                return getRuleContext(StatementSeparatorContext.self, i)
            }
            internal
            func statement() -> [StatementContext] {
                return getRuleContexts(StatementContext.self)
            }
            internal
            func statement(_ i: Int) -> StatementContext? {
                return getRuleContext(StatementContext.self, i)
            }
            internal
            func UNTIL() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.UNTIL.rawValue, 0)
            }
            internal
            func DO() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.DO.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_whileStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterWhileStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitWhileStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitWhileStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitWhileStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func whileStatement() throws -> WhileStatementContext {
        var _localctx: WhileStatementContext
        _localctx = WhileStatementContext(_ctx, getState())
        try enterRule(_localctx, 104, DiffLangParser.RULE_whileStatement)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             setState(935)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .WHILE:
                 try enterOuterAlt(_localctx, 1)
                 setState(893)
                 try match(DiffLangParser.Tokens.WHILE.rawValue)
                 setState(894)
                 try expression()
                 setState(896);
                 try _errHandler.sync(self)
                 _alt = 1;
                 repeat {
                     switch (_alt) {
                     case 1:
                         setState(895)
                         try statementSeparator()


                         break
                     default:
                         throw ANTLRException.recognition(e: NoViableAltException(self))
                     }
                     setState(898);
                     try _errHandler.sync(self)
                     _alt = try getInterpreter().adaptivePredict(_input,97,_ctx)
                 } while (_alt != 2 && _alt !=  ATN.INVALID_ALT_NUMBER)
                 setState(908)
                 try _errHandler.sync(self)
                 _alt = try getInterpreter().adaptivePredict(_input,99,_ctx)
                 while (_alt != 2 && _alt != ATN.INVALID_ALT_NUMBER) {
                     if ( _alt==1 ) {
                         setState(900)
                         try statement()
                         setState(902);
                         try _errHandler.sync(self)
                         _alt = 1;
                         repeat {
                             switch (_alt) {
                             case 1:
                                 setState(901)
                                 try statementSeparator()


                                 break
                             default:
                                 throw ANTLRException.recognition(e: NoViableAltException(self))
                             }
                             setState(904);
                             try _errHandler.sync(self)
                             _alt = try getInterpreter().adaptivePredict(_input,98,_ctx)
                         } while (_alt != 2 && _alt !=  ATN.INVALID_ALT_NUMBER)


                     }
                     setState(910)
                     try _errHandler.sync(self)
                     _alt = try getInterpreter().adaptivePredict(_input,99,_ctx)
                 }
                 setState(913)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 if (_la == DiffLangParser.Tokens.UNTIL.rawValue) {
                     setState(911)
                     try match(DiffLangParser.Tokens.UNTIL.rawValue)
                     setState(912)
                     try expression()

                 }


                 break

             case .DO:
                 try enterOuterAlt(_localctx, 2)
                 setState(915)
                 try match(DiffLangParser.Tokens.DO.rawValue)
                 setState(917)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 repeat {
                     setState(916)
                     try statementSeparator()


                     setState(919);
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 } while (_la == DiffLangParser.Tokens.COLON.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue)
                 setState(929)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (((Int64(_la) & ~0x3f) == 0 && ((Int64(1) << _la) & 70030003798496) != 0) || _la == DiffLangParser.Tokens.STRING_IDENTIFIER.rawValue || _la == DiffLangParser.Tokens.IDENTIFIER.rawValue) {
                     setState(921)
                     try statement()
                     setState(923)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                     repeat {
                         setState(922)
                         try statementSeparator()


                         setState(925);
                         try _errHandler.sync(self)
                         _la = try _input.LA(1)
                     } while (_la == DiffLangParser.Tokens.COLON.rawValue || _la == DiffLangParser.Tokens.EOL.rawValue)


                     setState(931)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }
                 setState(932)
                 try match(DiffLangParser.Tokens.UNTIL.rawValue)
                 setState(933)
                 try expression()

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class GotoStatementContext: ParserRuleContext {
            internal
            func GOTO() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.GOTO.rawValue, 0)
            }
            internal
            func targetLabel() -> TargetLabelContext? {
                return getRuleContext(TargetLabelContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_gotoStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterGotoStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitGotoStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitGotoStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitGotoStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func gotoStatement() throws -> GotoStatementContext {
        var _localctx: GotoStatementContext
        _localctx = GotoStatementContext(_ctx, getState())
        try enterRule(_localctx, 106, DiffLangParser.RULE_gotoStatement)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(937)
             try match(DiffLangParser.Tokens.GOTO.rawValue)
             setState(938)
             try targetLabel()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class GosubStatementContext: ParserRuleContext {
            internal
            func GOSUB() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.GOSUB.rawValue, 0)
            }
            internal
            func targetLabel() -> TargetLabelContext? {
                return getRuleContext(TargetLabelContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_gosubStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterGosubStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitGosubStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitGosubStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitGosubStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func gosubStatement() throws -> GosubStatementContext {
        var _localctx: GosubStatementContext
        _localctx = GosubStatementContext(_ctx, getState())
        try enterRule(_localctx, 108, DiffLangParser.RULE_gosubStatement)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(940)
             try match(DiffLangParser.Tokens.GOSUB.rawValue)
             setState(941)
             try targetLabel()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ReturnStatementContext: ParserRuleContext {
            internal
            func RETURN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RETURN.rawValue, 0)
            }
            internal
            func expression() -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_returnStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterReturnStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitReturnStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitReturnStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitReturnStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func returnStatement() throws -> ReturnStatementContext {
        var _localctx: ReturnStatementContext
        _localctx = ReturnStatementContext(_ctx, getState())
        try enterRule(_localctx, 110, DiffLangParser.RULE_returnStatement)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(943)
             try match(DiffLangParser.Tokens.RETURN.rawValue)
             setState(945)
             try _errHandler.sync(self)
             switch (try getInterpreter().adaptivePredict(_input,105,_ctx)) {
             case 1:
                 setState(944)
                 try expression()

                 break
             default: break
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CallStatementContext: ParserRuleContext {
            internal
            func moduleCall() -> ModuleCallContext? {
                return getRuleContext(ModuleCallContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_callStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCallStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCallStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCallStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCallStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func callStatement() throws -> CallStatementContext {
        var _localctx: CallStatementContext
        _localctx = CallStatementContext(_ctx, getState())
        try enterRule(_localctx, 112, DiffLangParser.RULE_callStatement)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(947)
             try moduleCall()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ModuleCallContext: ParserRuleContext {
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
            internal
            func argumentList() -> ArgumentListContext? {
                return getRuleContext(ArgumentListContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_moduleCall
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterModuleCall(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitModuleCall(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitModuleCall(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitModuleCall(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func moduleCall() throws -> ModuleCallContext {
        var _localctx: ModuleCallContext
        _localctx = ModuleCallContext(_ctx, getState())
        try enterRule(_localctx, 114, DiffLangParser.RULE_moduleCall)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(949)
             try identifier()
             setState(951)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (_la == DiffLangParser.Tokens.LPAREN.rawValue) {
                 setState(950)
                 try argumentList()

             }


        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ArgumentListContext: ParserRuleContext {
            internal
            func LPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LPAREN.rawValue, 0)
            }
            internal
            func argument() -> [ArgumentContext] {
                return getRuleContexts(ArgumentContext.self)
            }
            internal
            func argument(_ i: Int) -> ArgumentContext? {
                return getRuleContext(ArgumentContext.self, i)
            }
            internal
            func RPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RPAREN.rawValue, 0)
            }
            internal
            func COMMA() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.COMMA.rawValue)
            }
            internal
            func COMMA(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_argumentList
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterArgumentList(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitArgumentList(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitArgumentList(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitArgumentList(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func argumentList() throws -> ArgumentListContext {
        var _localctx: ArgumentListContext
        _localctx = ArgumentListContext(_ctx, getState())
        try enterRule(_localctx, 116, DiffLangParser.RULE_argumentList)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(953)
             try match(DiffLangParser.Tokens.LPAREN.rawValue)
             setState(954)
             try argument()
             setState(959)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.COMMA.rawValue) {
                 setState(955)
                 try match(DiffLangParser.Tokens.COMMA.rawValue)
                 setState(956)
                 try argument()


                 setState(961)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }
             setState(962)
             try match(DiffLangParser.Tokens.RPAREN.rawValue)

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ArgumentContext: ParserRuleContext {
            internal
            func expression() -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, 0)
            }
            internal
            func valueArray() -> ValueArrayContext? {
                return getRuleContext(ValueArrayContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_argument
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterArgument(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitArgument(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitArgument(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitArgument(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func argument() throws -> ArgumentContext {
        var _localctx: ArgumentContext
        _localctx = ArgumentContext(_ctx, getState())
        try enterRule(_localctx, 118, DiffLangParser.RULE_argument)
        defer {
                try! exitRule()
        }
        do {
             setState(966)
             try _errHandler.sync(self)
             switch(try getInterpreter().adaptivePredict(_input,108, _ctx)) {
             case 1:
                 try enterOuterAlt(_localctx, 1)
                 setState(964)
                 try expression()

                 break
             case 2:
                 try enterOuterAlt(_localctx, 2)
                 setState(965)
                 try valueArray()

                 break
             default: break
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class InputStatementContext: ParserRuleContext {
            internal
            func INPUT() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.INPUT.rawValue, 0)
            }
            internal
            func ioTarget() -> [IoTargetContext] {
                return getRuleContexts(IoTargetContext.self)
            }
            internal
            func ioTarget(_ i: Int) -> IoTargetContext? {
                return getRuleContext(IoTargetContext.self, i)
            }
            internal
            func COMMA() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.COMMA.rawValue)
            }
            internal
            func COMMA(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_inputStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterInputStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitInputStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitInputStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitInputStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func inputStatement() throws -> InputStatementContext {
        var _localctx: InputStatementContext
        _localctx = InputStatementContext(_ctx, getState())
        try enterRule(_localctx, 120, DiffLangParser.RULE_inputStatement)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(968)
             try match(DiffLangParser.Tokens.INPUT.rawValue)
             setState(969)
             try ioTarget()
             setState(974)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.COMMA.rawValue) {
                 setState(970)
                 try match(DiffLangParser.Tokens.COMMA.rawValue)
                 setState(971)
                 try ioTarget()


                 setState(976)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ReadStatementContext: ParserRuleContext {
            internal
            func READ() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.READ.rawValue, 0)
            }
            internal
            func ioTarget() -> [IoTargetContext] {
                return getRuleContexts(IoTargetContext.self)
            }
            internal
            func ioTarget(_ i: Int) -> IoTargetContext? {
                return getRuleContext(IoTargetContext.self, i)
            }
            internal
            func COMMA() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.COMMA.rawValue)
            }
            internal
            func COMMA(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_readStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterReadStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitReadStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitReadStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitReadStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func readStatement() throws -> ReadStatementContext {
        var _localctx: ReadStatementContext
        _localctx = ReadStatementContext(_ctx, getState())
        try enterRule(_localctx, 122, DiffLangParser.RULE_readStatement)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(977)
             try match(DiffLangParser.Tokens.READ.rawValue)
             setState(978)
             try ioTarget()
             setState(983)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.COMMA.rawValue) {
                 setState(979)
                 try match(DiffLangParser.Tokens.COMMA.rawValue)
                 setState(980)
                 try ioTarget()


                 setState(985)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class DataStatementContext: ParserRuleContext {
            internal
            func DATA() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.DATA.rawValue, 0)
            }
            internal
            func expression() -> [ExpressionContext] {
                return getRuleContexts(ExpressionContext.self)
            }
            internal
            func expression(_ i: Int) -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, i)
            }
            internal
            func COMMA() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.COMMA.rawValue)
            }
            internal
            func COMMA(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_dataStatement
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterDataStatement(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitDataStatement(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitDataStatement(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitDataStatement(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func dataStatement() throws -> DataStatementContext {
        var _localctx: DataStatementContext
        _localctx = DataStatementContext(_ctx, getState())
        try enterRule(_localctx, 124, DiffLangParser.RULE_dataStatement)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(986)
             try match(DiffLangParser.Tokens.DATA.rawValue)
             setState(987)
             try expression()
             setState(992)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.COMMA.rawValue) {
                 setState(988)
                 try match(DiffLangParser.Tokens.COMMA.rawValue)
                 setState(989)
                 try expression()


                 setState(994)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class IoTargetContext: ParserRuleContext {
            internal
            func lvalue() -> LvalueContext? {
                return getRuleContext(LvalueContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_ioTarget
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterIoTarget(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitIoTarget(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitIoTarget(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitIoTarget(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func ioTarget() throws -> IoTargetContext {
        var _localctx: IoTargetContext
        _localctx = IoTargetContext(_ctx, getState())
        try enterRule(_localctx, 126, DiffLangParser.RULE_ioTarget)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(995)
             try lvalue()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class TargetLabelContext: ParserRuleContext {
            internal
            func INTEGER() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.INTEGER.rawValue, 0)
            }
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
            internal
            func STRING() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.STRING.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_targetLabel
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterTargetLabel(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitTargetLabel(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitTargetLabel(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitTargetLabel(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func targetLabel() throws -> TargetLabelContext {
        var _localctx: TargetLabelContext
        _localctx = TargetLabelContext(_ctx, getState())
        try enterRule(_localctx, 128, DiffLangParser.RULE_targetLabel)
        defer {
                try! exitRule()
        }
        do {
             setState(1000)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .INTEGER:
                 try enterOuterAlt(_localctx, 1)
                 setState(997)
                 try match(DiffLangParser.Tokens.INTEGER.rawValue)

                 break
             case .OPEN:fallthrough
             case .WHERE:fallthrough
             case .TRANSITION:fallthrough
             case .INVERSE:fallthrough
             case .STRING_IDENTIFIER:fallthrough
             case .IDENTIFIER:
                 try enterOuterAlt(_localctx, 2)
                 setState(998)
                 try identifier()

                 break

             case .STRING:
                 try enterOuterAlt(_localctx, 3)
                 setState(999)
                 try match(DiffLangParser.Tokens.STRING.rawValue)

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ArrayIndicesContext: ParserRuleContext {
            internal
            func LBRACK() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LBRACK.rawValue, 0)
            }
            internal
            func expression() -> [ExpressionContext] {
                return getRuleContexts(ExpressionContext.self)
            }
            internal
            func expression(_ i: Int) -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, i)
            }
            internal
            func RBRACK() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RBRACK.rawValue, 0)
            }
            internal
            func COMMA() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.COMMA.rawValue)
            }
            internal
            func COMMA(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_arrayIndices
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterArrayIndices(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitArrayIndices(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitArrayIndices(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitArrayIndices(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func arrayIndices() throws -> ArrayIndicesContext {
        var _localctx: ArrayIndicesContext
        _localctx = ArrayIndicesContext(_ctx, getState())
        try enterRule(_localctx, 130, DiffLangParser.RULE_arrayIndices)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1002)
             try match(DiffLangParser.Tokens.LBRACK.rawValue)
             setState(1003)
             try expression()
             setState(1008)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.COMMA.rawValue) {
                 setState(1004)
                 try match(DiffLangParser.Tokens.COMMA.rawValue)
                 setState(1005)
                 try expression()


                 setState(1010)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }
             setState(1011)
             try match(DiffLangParser.Tokens.RBRACK.rawValue)

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ValueArrayContext: ParserRuleContext {
            internal
            func LBRACE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LBRACE.rawValue, 0)
            }
            internal
            func RBRACE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RBRACE.rawValue, 0)
            }
            internal
            func valueArrayExpression() -> [ValueArrayExpressionContext] {
                return getRuleContexts(ValueArrayExpressionContext.self)
            }
            internal
            func valueArrayExpression(_ i: Int) -> ValueArrayExpressionContext? {
                return getRuleContext(ValueArrayExpressionContext.self, i)
            }
            internal
            func COMMA() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.COMMA.rawValue)
            }
            internal
            func COMMA(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_valueArray
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterValueArray(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitValueArray(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitValueArray(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitValueArray(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func valueArray() throws -> ValueArrayContext {
        var _localctx: ValueArrayContext
        _localctx = ValueArrayContext(_ctx, getState())
        try enterRule(_localctx, 132, DiffLangParser.RULE_valueArray)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1013)
             try match(DiffLangParser.Tokens.LBRACE.rawValue)
             setState(1022)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (((Int64(_la) & ~0x3f) == 0 && ((Int64(1) << _la) & 19984723346457056) != 0) || ((Int64((_la - 82)) & ~0x3f) == 0 && ((Int64(1) << (_la - 82)) & 32837883) != 0)) {
                 setState(1014)
                 try valueArrayExpression()
                 setState(1019)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 while (_la == DiffLangParser.Tokens.COMMA.rawValue) {
                     setState(1015)
                     try match(DiffLangParser.Tokens.COMMA.rawValue)
                     setState(1016)
                     try valueArrayExpression()


                     setState(1021)
                     try _errHandler.sync(self)
                     _la = try _input.LA(1)
                 }

             }

             setState(1024)
             try match(DiffLangParser.Tokens.RBRACE.rawValue)

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ValueArrayExpressionContext: ParserRuleContext {
            internal
            func LPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LPAREN.rawValue, 0)
            }
            internal
            func expression() -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, 0)
            }
            internal
            func RPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RPAREN.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_valueArrayExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterValueArrayExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitValueArrayExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitValueArrayExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitValueArrayExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func valueArrayExpression() throws -> ValueArrayExpressionContext {
        var _localctx: ValueArrayExpressionContext
        _localctx = ValueArrayExpressionContext(_ctx, getState())
        try enterRule(_localctx, 134, DiffLangParser.RULE_valueArrayExpression)
        defer {
                try! exitRule()
        }
        do {
             setState(1031)
             try _errHandler.sync(self)
             switch(try getInterpreter().adaptivePredict(_input,116, _ctx)) {
             case 1:
                 try enterOuterAlt(_localctx, 1)
                 setState(1026)
                 try match(DiffLangParser.Tokens.LPAREN.rawValue)
                 setState(1027)
                 try expression()
                 setState(1028)
                 try match(DiffLangParser.Tokens.RPAREN.rawValue)

                 break
             case 2:
                 try enterOuterAlt(_localctx, 2)
                 setState(1030)
                 try expression()

                 break
             default: break
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ExpressionContext: ParserRuleContext {
            internal
            func logicalOrExpression() -> LogicalOrExpressionContext? {
                return getRuleContext(LogicalOrExpressionContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_expression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func expression() throws -> ExpressionContext {
        var _localctx: ExpressionContext
        _localctx = ExpressionContext(_ctx, getState())
        try enterRule(_localctx, 136, DiffLangParser.RULE_expression)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1033)
             try logicalOrExpression()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class LogicalOrExpressionContext: ParserRuleContext {
            internal
            func logicalXorExpression() -> [LogicalXorExpressionContext] {
                return getRuleContexts(LogicalXorExpressionContext.self)
            }
            internal
            func logicalXorExpression(_ i: Int) -> LogicalXorExpressionContext? {
                return getRuleContext(LogicalXorExpressionContext.self, i)
            }
            internal
            func OROR() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.OROR.rawValue)
            }
            internal
            func OROR(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.OROR.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_logicalOrExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterLogicalOrExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitLogicalOrExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitLogicalOrExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitLogicalOrExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func logicalOrExpression() throws -> LogicalOrExpressionContext {
        var _localctx: LogicalOrExpressionContext
        _localctx = LogicalOrExpressionContext(_ctx, getState())
        try enterRule(_localctx, 138, DiffLangParser.RULE_logicalOrExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1035)
             try logicalXorExpression()
             setState(1040)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.OROR.rawValue) {
                 setState(1036)
                 try match(DiffLangParser.Tokens.OROR.rawValue)
                 setState(1037)
                 try logicalXorExpression()


                 setState(1042)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class LogicalXorExpressionContext: ParserRuleContext {
            internal
            func logicalAndExpression() -> [LogicalAndExpressionContext] {
                return getRuleContexts(LogicalAndExpressionContext.self)
            }
            internal
            func logicalAndExpression(_ i: Int) -> LogicalAndExpressionContext? {
                return getRuleContext(LogicalAndExpressionContext.self, i)
            }
            internal
            func XORXOR() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.XORXOR.rawValue)
            }
            internal
            func XORXOR(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.XORXOR.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_logicalXorExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterLogicalXorExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitLogicalXorExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitLogicalXorExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitLogicalXorExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func logicalXorExpression() throws -> LogicalXorExpressionContext {
        var _localctx: LogicalXorExpressionContext
        _localctx = LogicalXorExpressionContext(_ctx, getState())
        try enterRule(_localctx, 140, DiffLangParser.RULE_logicalXorExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1043)
             try logicalAndExpression()
             setState(1048)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.XORXOR.rawValue) {
                 setState(1044)
                 try match(DiffLangParser.Tokens.XORXOR.rawValue)
                 setState(1045)
                 try logicalAndExpression()


                 setState(1050)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class LogicalAndExpressionContext: ParserRuleContext {
            internal
            func bitwiseOrExpression() -> [BitwiseOrExpressionContext] {
                return getRuleContexts(BitwiseOrExpressionContext.self)
            }
            internal
            func bitwiseOrExpression(_ i: Int) -> BitwiseOrExpressionContext? {
                return getRuleContext(BitwiseOrExpressionContext.self, i)
            }
            internal
            func ANDAND() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.ANDAND.rawValue)
            }
            internal
            func ANDAND(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.ANDAND.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_logicalAndExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterLogicalAndExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitLogicalAndExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitLogicalAndExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitLogicalAndExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func logicalAndExpression() throws -> LogicalAndExpressionContext {
        var _localctx: LogicalAndExpressionContext
        _localctx = LogicalAndExpressionContext(_ctx, getState())
        try enterRule(_localctx, 142, DiffLangParser.RULE_logicalAndExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1051)
             try bitwiseOrExpression()
             setState(1056)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.ANDAND.rawValue) {
                 setState(1052)
                 try match(DiffLangParser.Tokens.ANDAND.rawValue)
                 setState(1053)
                 try bitwiseOrExpression()


                 setState(1058)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class BitwiseOrExpressionContext: ParserRuleContext {
            internal
            func bitwiseXorExpression() -> [BitwiseXorExpressionContext] {
                return getRuleContexts(BitwiseXorExpressionContext.self)
            }
            internal
            func bitwiseXorExpression(_ i: Int) -> BitwiseXorExpressionContext? {
                return getRuleContext(BitwiseXorExpressionContext.self, i)
            }
            internal
            func BIT_OR() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.BIT_OR.rawValue)
            }
            internal
            func BIT_OR(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.BIT_OR.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_bitwiseOrExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterBitwiseOrExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitBitwiseOrExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitBitwiseOrExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitBitwiseOrExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func bitwiseOrExpression() throws -> BitwiseOrExpressionContext {
        var _localctx: BitwiseOrExpressionContext
        _localctx = BitwiseOrExpressionContext(_ctx, getState())
        try enterRule(_localctx, 144, DiffLangParser.RULE_bitwiseOrExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1059)
             try bitwiseXorExpression()
             setState(1064)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.BIT_OR.rawValue) {
                 setState(1060)
                 try match(DiffLangParser.Tokens.BIT_OR.rawValue)
                 setState(1061)
                 try bitwiseXorExpression()


                 setState(1066)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class BitwiseXorExpressionContext: ParserRuleContext {
            internal
            func bitwiseAndExpression() -> [BitwiseAndExpressionContext] {
                return getRuleContexts(BitwiseAndExpressionContext.self)
            }
            internal
            func bitwiseAndExpression(_ i: Int) -> BitwiseAndExpressionContext? {
                return getRuleContext(BitwiseAndExpressionContext.self, i)
            }
            internal
            func BIT_XOR() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.BIT_XOR.rawValue)
            }
            internal
            func BIT_XOR(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.BIT_XOR.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_bitwiseXorExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterBitwiseXorExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitBitwiseXorExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitBitwiseXorExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitBitwiseXorExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func bitwiseXorExpression() throws -> BitwiseXorExpressionContext {
        var _localctx: BitwiseXorExpressionContext
        _localctx = BitwiseXorExpressionContext(_ctx, getState())
        try enterRule(_localctx, 146, DiffLangParser.RULE_bitwiseXorExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1067)
             try bitwiseAndExpression()
             setState(1072)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.BIT_XOR.rawValue) {
                 setState(1068)
                 try match(DiffLangParser.Tokens.BIT_XOR.rawValue)
                 setState(1069)
                 try bitwiseAndExpression()


                 setState(1074)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class BitwiseAndExpressionContext: ParserRuleContext {
            internal
            func equalityExpression() -> [EqualityExpressionContext] {
                return getRuleContexts(EqualityExpressionContext.self)
            }
            internal
            func equalityExpression(_ i: Int) -> EqualityExpressionContext? {
                return getRuleContext(EqualityExpressionContext.self, i)
            }
            internal
            func BIT_AND() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.BIT_AND.rawValue)
            }
            internal
            func BIT_AND(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.BIT_AND.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_bitwiseAndExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterBitwiseAndExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitBitwiseAndExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitBitwiseAndExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitBitwiseAndExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func bitwiseAndExpression() throws -> BitwiseAndExpressionContext {
        var _localctx: BitwiseAndExpressionContext
        _localctx = BitwiseAndExpressionContext(_ctx, getState())
        try enterRule(_localctx, 148, DiffLangParser.RULE_bitwiseAndExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1075)
             try equalityExpression()
             setState(1080)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.BIT_AND.rawValue) {
                 setState(1076)
                 try match(DiffLangParser.Tokens.BIT_AND.rawValue)
                 setState(1077)
                 try equalityExpression()


                 setState(1082)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class EqualityExpressionContext: ParserRuleContext {
            internal
            func relationalExpression() -> [RelationalExpressionContext] {
                return getRuleContexts(RelationalExpressionContext.self)
            }
            internal
            func relationalExpression(_ i: Int) -> RelationalExpressionContext? {
                return getRuleContext(RelationalExpressionContext.self, i)
            }
            internal
            func EQEQ() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EQEQ.rawValue)
            }
            internal
            func EQEQ(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EQEQ.rawValue, i)
            }
            internal
            func NEQ() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.NEQ.rawValue)
            }
            internal
            func NEQ(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.NEQ.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_equalityExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterEqualityExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitEqualityExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitEqualityExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitEqualityExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func equalityExpression() throws -> EqualityExpressionContext {
        var _localctx: EqualityExpressionContext
        _localctx = EqualityExpressionContext(_ctx, getState())
        try enterRule(_localctx, 150, DiffLangParser.RULE_equalityExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1083)
             try relationalExpression()
             setState(1088)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.EQEQ.rawValue || _la == DiffLangParser.Tokens.NEQ.rawValue) {
                 setState(1084)
                 _la = try _input.LA(1)
                 if (!(_la == DiffLangParser.Tokens.EQEQ.rawValue || _la == DiffLangParser.Tokens.NEQ.rawValue)) {
                 try _errHandler.recoverInline(self)
                 }
                 else {
                     _errHandler.reportMatch(self)
                     try consume()
                 }
                 setState(1085)
                 try relationalExpression()


                 setState(1090)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class RelationalExpressionContext: ParserRuleContext {
            internal
            func shiftExpression() -> [ShiftExpressionContext] {
                return getRuleContexts(ShiftExpressionContext.self)
            }
            internal
            func shiftExpression(_ i: Int) -> ShiftExpressionContext? {
                return getRuleContext(ShiftExpressionContext.self, i)
            }
            internal
            func LT() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.LT.rawValue)
            }
            internal
            func LT(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LT.rawValue, i)
            }
            internal
            func LE() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.LE.rawValue)
            }
            internal
            func LE(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LE.rawValue, i)
            }
            internal
            func GT() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.GT.rawValue)
            }
            internal
            func GT(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.GT.rawValue, i)
            }
            internal
            func GE() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.GE.rawValue)
            }
            internal
            func GE(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.GE.rawValue, i)
            }
            internal
            func SPACESHIP() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.SPACESHIP.rawValue)
            }
            internal
            func SPACESHIP(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.SPACESHIP.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_relationalExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterRelationalExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitRelationalExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitRelationalExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitRelationalExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func relationalExpression() throws -> RelationalExpressionContext {
        var _localctx: RelationalExpressionContext
        _localctx = RelationalExpressionContext(_ctx, getState())
        try enterRule(_localctx, 152, DiffLangParser.RULE_relationalExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1091)
             try shiftExpression()
             setState(1096)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (((Int64((_la - 71)) & ~0x3f) == 0 && ((Int64(1) << (_la - 71)) & 31) != 0)) {
                 setState(1092)
                 _la = try _input.LA(1)
                 if (!(((Int64((_la - 71)) & ~0x3f) == 0 && ((Int64(1) << (_la - 71)) & 31) != 0))) {
                 try _errHandler.recoverInline(self)
                 }
                 else {
                     _errHandler.reportMatch(self)
                     try consume()
                 }
                 setState(1093)
                 try shiftExpression()


                 setState(1098)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class ShiftExpressionContext: ParserRuleContext {
            internal
            func additiveExpression() -> [AdditiveExpressionContext] {
                return getRuleContexts(AdditiveExpressionContext.self)
            }
            internal
            func additiveExpression(_ i: Int) -> AdditiveExpressionContext? {
                return getRuleContext(AdditiveExpressionContext.self, i)
            }
            internal
            func LSHIFT() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.LSHIFT.rawValue)
            }
            internal
            func LSHIFT(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LSHIFT.rawValue, i)
            }
            internal
            func RSHIFT() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.RSHIFT.rawValue)
            }
            internal
            func RSHIFT(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RSHIFT.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_shiftExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterShiftExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitShiftExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitShiftExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitShiftExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func shiftExpression() throws -> ShiftExpressionContext {
        var _localctx: ShiftExpressionContext
        _localctx = ShiftExpressionContext(_ctx, getState())
        try enterRule(_localctx, 154, DiffLangParser.RULE_shiftExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1099)
             try additiveExpression()
             setState(1104)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.LSHIFT.rawValue || _la == DiffLangParser.Tokens.RSHIFT.rawValue) {
                 setState(1100)
                 _la = try _input.LA(1)
                 if (!(_la == DiffLangParser.Tokens.LSHIFT.rawValue || _la == DiffLangParser.Tokens.RSHIFT.rawValue)) {
                 try _errHandler.recoverInline(self)
                 }
                 else {
                     _errHandler.reportMatch(self)
                     try consume()
                 }
                 setState(1101)
                 try additiveExpression()


                 setState(1106)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class AdditiveExpressionContext: ParserRuleContext {
            internal
            func multiplicativeExpression() -> [MultiplicativeExpressionContext] {
                return getRuleContexts(MultiplicativeExpressionContext.self)
            }
            internal
            func multiplicativeExpression(_ i: Int) -> MultiplicativeExpressionContext? {
                return getRuleContext(MultiplicativeExpressionContext.self, i)
            }
            internal
            func PLUS() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.PLUS.rawValue)
            }
            internal
            func PLUS(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.PLUS.rawValue, i)
            }
            internal
            func MINUS() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.MINUS.rawValue)
            }
            internal
            func MINUS(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.MINUS.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_additiveExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterAdditiveExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitAdditiveExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitAdditiveExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitAdditiveExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func additiveExpression() throws -> AdditiveExpressionContext {
        var _localctx: AdditiveExpressionContext
        _localctx = AdditiveExpressionContext(_ctx, getState())
        try enterRule(_localctx, 156, DiffLangParser.RULE_additiveExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1107)
             try multiplicativeExpression()
             setState(1112)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (_la == DiffLangParser.Tokens.PLUS.rawValue || _la == DiffLangParser.Tokens.MINUS.rawValue) {
                 setState(1108)
                 _la = try _input.LA(1)
                 if (!(_la == DiffLangParser.Tokens.PLUS.rawValue || _la == DiffLangParser.Tokens.MINUS.rawValue)) {
                 try _errHandler.recoverInline(self)
                 }
                 else {
                     _errHandler.reportMatch(self)
                     try consume()
                 }
                 setState(1109)
                 try multiplicativeExpression()


                 setState(1114)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class MultiplicativeExpressionContext: ParserRuleContext {
            internal
            func powerExpression() -> [PowerExpressionContext] {
                return getRuleContexts(PowerExpressionContext.self)
            }
            internal
            func powerExpression(_ i: Int) -> PowerExpressionContext? {
                return getRuleContext(PowerExpressionContext.self, i)
            }
            internal
            func STAR() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.STAR.rawValue)
            }
            internal
            func STAR(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.STAR.rawValue, i)
            }
            internal
            func DIV() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.DIV.rawValue)
            }
            internal
            func DIV(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.DIV.rawValue, i)
            }
            internal
            func MOD() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.MOD.rawValue)
            }
            internal
            func MOD(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.MOD.rawValue, i)
            }
            internal
            func SLASH() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.SLASH.rawValue)
            }
            internal
            func SLASH(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.SLASH.rawValue, i)
            }
            internal
            func TENSOR_PRODUCT() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.TENSOR_PRODUCT.rawValue)
            }
            internal
            func TENSOR_PRODUCT(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.TENSOR_PRODUCT.rawValue, i)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_multiplicativeExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterMultiplicativeExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitMultiplicativeExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitMultiplicativeExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitMultiplicativeExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func multiplicativeExpression() throws -> MultiplicativeExpressionContext {
        var _localctx: MultiplicativeExpressionContext
        _localctx = MultiplicativeExpressionContext(_ctx, getState())
        try enterRule(_localctx, 158, DiffLangParser.RULE_multiplicativeExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1115)
             try powerExpression()
             setState(1120)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             while (((Int64((_la - 47)) & ~0x3f) == 0 && ((Int64(1) << (_la - 47)) & 61710090108929) != 0)) {
                 setState(1116)
                 _la = try _input.LA(1)
                 if (!(((Int64((_la - 47)) & ~0x3f) == 0 && ((Int64(1) << (_la - 47)) & 61710090108929) != 0))) {
                 try _errHandler.recoverInline(self)
                 }
                 else {
                     _errHandler.reportMatch(self)
                     try consume()
                 }
                 setState(1117)
                 try powerExpression()


                 setState(1122)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class PowerExpressionContext: ParserRuleContext {
            internal
            func unaryExpression() -> UnaryExpressionContext? {
                return getRuleContext(UnaryExpressionContext.self, 0)
            }
            internal
            func POW() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.POW.rawValue, 0)
            }
            internal
            func powerExpression() -> PowerExpressionContext? {
                return getRuleContext(PowerExpressionContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_powerExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterPowerExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitPowerExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitPowerExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitPowerExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func powerExpression() throws -> PowerExpressionContext {
        var _localctx: PowerExpressionContext
        _localctx = PowerExpressionContext(_ctx, getState())
        try enterRule(_localctx, 160, DiffLangParser.RULE_powerExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1123)
             try unaryExpression()
             setState(1126)
             try _errHandler.sync(self)
             _la = try _input.LA(1)
             if (_la == DiffLangParser.Tokens.POW.rawValue) {
                 setState(1124)
                 try match(DiffLangParser.Tokens.POW.rawValue)
                 setState(1125)
                 try powerExpression()

             }


        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class UnaryExpressionContext: ParserRuleContext {
            internal
            func unaryExpression() -> UnaryExpressionContext? {
                return getRuleContext(UnaryExpressionContext.self, 0)
            }
            internal
            func PLUS() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.PLUS.rawValue, 0)
            }
            internal
            func MINUS() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.MINUS.rawValue, 0)
            }
            internal
            func BANG() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.BANG.rawValue, 0)
            }
            internal
            func INC() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.INC.rawValue, 0)
            }
            internal
            func DEC() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.DEC.rawValue, 0)
            }
            internal
            func primaryExpression() -> PrimaryExpressionContext? {
                return getRuleContext(PrimaryExpressionContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_unaryExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterUnaryExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitUnaryExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitUnaryExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitUnaryExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func unaryExpression() throws -> UnaryExpressionContext {
        var _localctx: UnaryExpressionContext
        _localctx = UnaryExpressionContext(_ctx, getState())
        try enterRule(_localctx, 162, DiffLangParser.RULE_unaryExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             setState(1131)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .INC:fallthrough
             case .DEC:fallthrough
             case .PLUS:fallthrough
             case .MINUS:fallthrough
             case .BANG:
                 try enterOuterAlt(_localctx, 1)
                 setState(1128)
                 _la = try _input.LA(1)
                 if (!(((Int64((_la - 82)) & ~0x3f) == 0 && ((Int64(1) << (_la - 82)) & 4291) != 0))) {
                 try _errHandler.recoverInline(self)
                 }
                 else {
                     _errHandler.reportMatch(self)
                     try consume()
                 }
                 setState(1129)
                 try unaryExpression()

                 break
             case .OPEN:fallthrough
             case .WHERE:fallthrough
             case .TRANSITION:fallthrough
             case .INVERSE:fallthrough
             case .TRUE:fallthrough
             case .FALSE:fallthrough
             case .LPAREN:fallthrough
             case .LBRACE:fallthrough
             case .NABLA:fallthrough
             case .FLAT:fallthrough
             case .SHARP:fallthrough
             case .BAR_HASH:fallthrough
             case .STRING:fallthrough
             case .HEX_NUMBER:fallthrough
             case .FLOAT_NUMBER:fallthrough
             case .INTEGER:fallthrough
             case .STRING_IDENTIFIER:fallthrough
             case .IDENTIFIER:
                 try enterOuterAlt(_localctx, 2)
                 setState(1130)
                 try primaryExpression()

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class PrimaryExpressionContext: ParserRuleContext {
            internal
            func literal() -> LiteralContext? {
                return getRuleContext(LiteralContext.self, 0)
            }
            internal
            func variableReference() -> VariableReferenceContext? {
                return getRuleContext(VariableReferenceContext.self, 0)
            }
            internal
            func arrayIndices() -> ArrayIndicesContext? {
                return getRuleContext(ArrayIndicesContext.self, 0)
            }
            internal
            func callableName() -> CallableNameContext? {
                return getRuleContext(CallableNameContext.self, 0)
            }
            internal
            func argumentList() -> ArgumentListContext? {
                return getRuleContext(ArgumentListContext.self, 0)
            }
            internal
            func valueArray() -> ValueArrayContext? {
                return getRuleContext(ValueArrayContext.self, 0)
            }
            internal
            func BAR_HASH() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.BAR_HASH.rawValue, 0)
            }
            internal
            func expression() -> [ExpressionContext] {
                return getRuleContexts(ExpressionContext.self)
            }
            internal
            func expression(_ i: Int) -> ExpressionContext? {
                return getRuleContext(ExpressionContext.self, i)
            }
            internal
            func HASH_BAR() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.HASH_BAR.rawValue, 0)
            }
            internal
            func COMMA() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COMMA.rawValue, 0)
            }
            internal
            func LPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.LPAREN.rawValue, 0)
            }
            internal
            func RPAREN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.RPAREN.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_primaryExpression
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterPrimaryExpression(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitPrimaryExpression(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitPrimaryExpression(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitPrimaryExpression(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func primaryExpression() throws -> PrimaryExpressionContext {
        var _localctx: PrimaryExpressionContext
        _localctx = PrimaryExpressionContext(_ctx, getState())
        try enterRule(_localctx, 164, DiffLangParser.RULE_primaryExpression)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             setState(1154)
             try _errHandler.sync(self)
             switch(try getInterpreter().adaptivePredict(_input,132, _ctx)) {
             case 1:
                 try enterOuterAlt(_localctx, 1)
                 setState(1133)
                 try literal()

                 break
             case 2:
                 try enterOuterAlt(_localctx, 2)
                 setState(1134)
                 try variableReference()
                 setState(1136)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 if (_la == DiffLangParser.Tokens.LBRACK.rawValue) {
                     setState(1135)
                     try arrayIndices()

                 }


                 break
             case 3:
                 try enterOuterAlt(_localctx, 3)
                 setState(1138)
                 try callableName()
                 setState(1139)
                 try argumentList()

                 break
             case 4:
                 try enterOuterAlt(_localctx, 4)
                 setState(1141)
                 try valueArray()

                 break
             case 5:
                 try enterOuterAlt(_localctx, 5)
                 setState(1142)
                 try match(DiffLangParser.Tokens.BAR_HASH.rawValue)
                 setState(1143)
                 try expression()
                 setState(1146)
                 try _errHandler.sync(self)
                 _la = try _input.LA(1)
                 if (_la == DiffLangParser.Tokens.COMMA.rawValue) {
                     setState(1144)
                     try match(DiffLangParser.Tokens.COMMA.rawValue)
                     setState(1145)
                     try expression()

                 }

                 setState(1148)
                 try match(DiffLangParser.Tokens.HASH_BAR.rawValue)

                 break
             case 6:
                 try enterOuterAlt(_localctx, 6)
                 setState(1150)
                 try match(DiffLangParser.Tokens.LPAREN.rawValue)
                 setState(1151)
                 try expression()
                 setState(1152)
                 try match(DiffLangParser.Tokens.RPAREN.rawValue)

                 break
             default: break
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class CallableNameContext: ParserRuleContext {
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
            internal
            func NABLA() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.NABLA.rawValue, 0)
            }
            internal
            func FLAT() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.FLAT.rawValue, 0)
            }
            internal
            func SHARP() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.SHARP.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_callableName
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterCallableName(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitCallableName(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitCallableName(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitCallableName(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func callableName() throws -> CallableNameContext {
        var _localctx: CallableNameContext
        _localctx = CallableNameContext(_ctx, getState())
        try enterRule(_localctx, 166, DiffLangParser.RULE_callableName)
        defer {
                try! exitRule()
        }
        do {
             setState(1160)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .OPEN:fallthrough
             case .WHERE:fallthrough
             case .TRANSITION:fallthrough
             case .INVERSE:fallthrough
             case .STRING_IDENTIFIER:fallthrough
             case .IDENTIFIER:
                 try enterOuterAlt(_localctx, 1)
                 setState(1156)
                 try identifier()

                 break

             case .NABLA:
                 try enterOuterAlt(_localctx, 2)
                 setState(1157)
                 try match(DiffLangParser.Tokens.NABLA.rawValue)

                 break

             case .FLAT:
                 try enterOuterAlt(_localctx, 3)
                 setState(1158)
                 try match(DiffLangParser.Tokens.FLAT.rawValue)

                 break

             case .SHARP:
                 try enterOuterAlt(_localctx, 4)
                 setState(1159)
                 try match(DiffLangParser.Tokens.SHARP.rawValue)

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class LiteralContext: ParserRuleContext {
            internal
            func INTEGER() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.INTEGER.rawValue, 0)
            }
            internal
            func FLOAT_NUMBER() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.FLOAT_NUMBER.rawValue, 0)
            }
            internal
            func HEX_NUMBER() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.HEX_NUMBER.rawValue, 0)
            }
            internal
            func STRING() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.STRING.rawValue, 0)
            }
            internal
            func TRUE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.TRUE.rawValue, 0)
            }
            internal
            func FALSE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.FALSE.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_literal
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterLiteral(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitLiteral(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitLiteral(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitLiteral(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func literal() throws -> LiteralContext {
        var _localctx: LiteralContext
        _localctx = LiteralContext(_ctx, getState())
        try enterRule(_localctx, 168, DiffLangParser.RULE_literal)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1162)
             _la = try _input.LA(1)
             if (!(((Int64((_la - 48)) & ~0x3f) == 0 && ((Int64(1) << (_la - 48)) & 130604389193744387) != 0))) {
             try _errHandler.recoverInline(self)
             }
             else {
                 _errHandler.reportMatch(self)
                 try consume()
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class VariableReferenceContext: ParserRuleContext {
            internal
            func identifier() -> IdentifierContext? {
                return getRuleContext(IdentifierContext.self, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_variableReference
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterVariableReference(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitVariableReference(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitVariableReference(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitVariableReference(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func variableReference() throws -> VariableReferenceContext {
        var _localctx: VariableReferenceContext
        _localctx = VariableReferenceContext(_ctx, getState())
        try enterRule(_localctx, 170, DiffLangParser.RULE_variableReference)
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1164)
             try identifier()

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class IdentifierContext: ParserRuleContext {
            internal
            func IDENTIFIER() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.IDENTIFIER.rawValue, 0)
            }
            internal
            func STRING_IDENTIFIER() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.STRING_IDENTIFIER.rawValue, 0)
            }
            internal
            func OPEN() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.OPEN.rawValue, 0)
            }
            internal
            func WHERE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.WHERE.rawValue, 0)
            }
            internal
            func TRANSITION() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.TRANSITION.rawValue, 0)
            }
            internal
            func INVERSE() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.INVERSE.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_identifier
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterIdentifier(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitIdentifier(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitIdentifier(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitIdentifier(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func identifier() throws -> IdentifierContext {
        var _localctx: IdentifierContext
        _localctx = IdentifierContext(_ctx, getState())
        try enterRule(_localctx, 172, DiffLangParser.RULE_identifier)
        var _la: Int = 0
        defer {
                try! exitRule()
        }
        do {
             try enterOuterAlt(_localctx, 1)
             setState(1166)
             _la = try _input.LA(1)
             if (!(((Int64(_la) & ~0x3f) == 0 && ((Int64(1) << _la) & 480) != 0) || _la == DiffLangParser.Tokens.STRING_IDENTIFIER.rawValue || _la == DiffLangParser.Tokens.IDENTIFIER.rawValue)) {
             try _errHandler.recoverInline(self)
             }
             else {
                 _errHandler.reportMatch(self)
                 try consume()
             }

        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    internal class StatementSeparatorContext: ParserRuleContext {
            internal
            func EOL() -> [TerminalNode] {
                return getTokens(DiffLangParser.Tokens.EOL.rawValue)
            }
            internal
            func EOL(_ i:Int) -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.EOL.rawValue, i)
            }
            internal
            func COLON() -> TerminalNode? {
                return getToken(DiffLangParser.Tokens.COLON.rawValue, 0)
            }
        override internal
        func getRuleIndex() -> Int {
            return DiffLangParser.RULE_statementSeparator
        }
        override internal
        func enterRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.enterStatementSeparator(self)
            }
        }
        override internal
        func exitRule(_ listener: ParseTreeListener) {
            if let listener = listener as? DiffLangParserListener {
                listener.exitStatementSeparator(self)
            }
        }
        override internal
        func accept<T>(_ visitor: ParseTreeVisitor<T>) -> T? {
            if let visitor = visitor as? DiffLangParserVisitor {
                return visitor.visitStatementSeparator(self)
            }
            else if let visitor = visitor as? DiffLangParserBaseVisitor {
                return visitor.visitStatementSeparator(self)
            }
            else {
                 return visitor.visitChildren(self)
            }
        }
    }
    @discardableResult
     internal func statementSeparator() throws -> StatementSeparatorContext {
        var _localctx: StatementSeparatorContext
        _localctx = StatementSeparatorContext(_ctx, getState())
        try enterRule(_localctx, 174, DiffLangParser.RULE_statementSeparator)
        defer {
                try! exitRule()
        }
        do {
            var _alt:Int
             setState(1174)
             try _errHandler.sync(self)
             switch (DiffLangParser.Tokens(rawValue: try _input.LA(1))!) {
             case .EOL:
                 try enterOuterAlt(_localctx, 1)
                 setState(1169);
                 try _errHandler.sync(self)
                 _alt = 1;
                 repeat {
                     switch (_alt) {
                     case 1:
                         setState(1168)
                         try match(DiffLangParser.Tokens.EOL.rawValue)


                         break
                     default:
                         throw ANTLRException.recognition(e: NoViableAltException(self))
                     }
                     setState(1171);
                     try _errHandler.sync(self)
                     _alt = try getInterpreter().adaptivePredict(_input,134,_ctx)
                 } while (_alt != 2 && _alt !=  ATN.INVALID_ALT_NUMBER)

                 break

             case .COLON:
                 try enterOuterAlt(_localctx, 2)
                 setState(1173)
                 try match(DiffLangParser.Tokens.COLON.rawValue)

                 break
             default:
                 throw ANTLRException.recognition(e: NoViableAltException(self))
             }
        }
        catch ANTLRException.recognition(let re) {
            _localctx.exception = re
            _errHandler.reportError(self, re)
            try _errHandler.recover(self, re)
        }

        return _localctx
    }

    static let _serializedATN:[Int] = [
        4,1,114,1177,2,0,7,0,2,1,7,1,2,2,7,2,2,3,7,3,2,4,7,4,2,5,7,5,2,6,7,6,2,
        7,7,7,2,8,7,8,2,9,7,9,2,10,7,10,2,11,7,11,2,12,7,12,2,13,7,13,2,14,7,14,
        2,15,7,15,2,16,7,16,2,17,7,17,2,18,7,18,2,19,7,19,2,20,7,20,2,21,7,21,
        2,22,7,22,2,23,7,23,2,24,7,24,2,25,7,25,2,26,7,26,2,27,7,27,2,28,7,28,
        2,29,7,29,2,30,7,30,2,31,7,31,2,32,7,32,2,33,7,33,2,34,7,34,2,35,7,35,
        2,36,7,36,2,37,7,37,2,38,7,38,2,39,7,39,2,40,7,40,2,41,7,41,2,42,7,42,
        2,43,7,43,2,44,7,44,2,45,7,45,2,46,7,46,2,47,7,47,2,48,7,48,2,49,7,49,
        2,50,7,50,2,51,7,51,2,52,7,52,2,53,7,53,2,54,7,54,2,55,7,55,2,56,7,56,
        2,57,7,57,2,58,7,58,2,59,7,59,2,60,7,60,2,61,7,61,2,62,7,62,2,63,7,63,
        2,64,7,64,2,65,7,65,2,66,7,66,2,67,7,67,2,68,7,68,2,69,7,69,2,70,7,70,
        2,71,7,71,2,72,7,72,2,73,7,73,2,74,7,74,2,75,7,75,2,76,7,76,2,77,7,77,
        2,78,7,78,2,79,7,79,2,80,7,80,2,81,7,81,2,82,7,82,2,83,7,83,2,84,7,84,
        2,85,7,85,2,86,7,86,2,87,7,87,1,0,5,0,178,8,0,10,0,12,0,181,9,0,1,0,1,
        0,4,0,185,8,0,11,0,12,0,186,5,0,189,8,0,10,0,12,0,192,9,0,1,0,3,0,195,
        8,0,1,0,1,0,1,1,1,1,1,2,1,2,1,2,1,2,1,2,1,2,1,2,1,2,1,2,1,2,1,2,1,2,1,
        2,1,2,1,2,1,2,1,2,1,2,1,2,3,2,220,8,2,1,3,1,3,1,3,1,3,1,3,1,3,5,3,228,
        8,3,10,3,12,3,231,9,3,1,3,1,3,1,4,1,4,1,4,1,4,1,4,1,4,5,4,241,8,4,10,4,
        12,4,244,9,4,1,4,1,4,5,4,248,8,4,10,4,12,4,251,9,4,1,4,1,4,5,4,255,8,4,
        10,4,12,4,258,9,4,1,4,3,4,261,8,4,1,5,1,5,1,5,4,5,266,8,5,11,5,12,5,267,
        1,5,1,5,1,5,1,5,5,5,274,8,5,10,5,12,5,277,9,5,1,5,1,5,1,5,1,5,1,5,1,5,
        1,5,1,5,3,5,287,8,5,1,5,1,5,5,5,291,8,5,10,5,12,5,294,9,5,1,5,1,5,3,5,
        298,8,5,1,6,1,6,5,6,302,8,6,10,6,12,6,305,9,6,1,6,3,6,308,8,6,1,6,5,6,
        311,8,6,10,6,12,6,314,9,6,1,6,1,6,1,7,1,7,1,7,5,7,321,8,7,10,7,12,7,324,
        9,7,1,7,5,7,327,8,7,10,7,12,7,330,9,7,1,8,1,8,1,8,1,8,1,9,1,9,1,10,1,10,
        1,10,5,10,341,8,10,10,10,12,10,344,9,10,1,10,5,10,347,8,10,10,10,12,10,
        350,9,10,1,11,1,11,1,11,5,11,355,8,11,10,11,12,11,358,9,11,1,11,5,11,361,
        8,11,10,11,12,11,364,9,11,1,12,1,12,1,12,5,12,369,8,12,10,12,12,12,372,
        9,12,1,12,3,12,375,8,12,1,13,1,13,1,13,5,13,380,8,13,10,13,12,13,383,9,
        13,1,13,5,13,386,8,13,10,13,12,13,389,9,13,1,14,1,14,1,14,5,14,394,8,14,
        10,14,12,14,397,9,14,1,14,5,14,400,8,14,10,14,12,14,403,9,14,1,15,1,15,
        5,15,407,8,15,10,15,12,15,410,9,15,1,15,1,15,3,15,414,8,15,1,16,1,16,1,
        16,5,16,419,8,16,10,16,12,16,422,9,16,1,16,3,16,425,8,16,1,17,1,17,5,17,
        429,8,17,10,17,12,17,432,9,17,1,18,1,18,5,18,436,8,18,10,18,12,18,439,
        9,18,1,18,3,18,442,8,18,1,18,5,18,445,8,18,10,18,12,18,448,9,18,1,18,1,
        18,1,18,5,18,453,8,18,10,18,12,18,456,9,18,1,18,1,18,5,18,460,8,18,10,
        18,12,18,463,9,18,1,18,1,18,3,18,467,8,18,1,19,1,19,1,19,5,19,472,8,19,
        10,19,12,19,475,9,19,1,19,5,19,478,8,19,10,19,12,19,481,9,19,1,20,1,20,
        3,20,485,8,20,1,20,3,20,488,8,20,1,20,1,20,1,21,1,21,1,21,1,21,1,21,1,
        21,1,21,5,21,499,8,21,10,21,12,21,502,9,21,1,21,3,21,505,8,21,1,21,5,21,
        508,8,21,10,21,12,21,511,9,21,1,21,1,21,1,21,5,21,516,8,21,10,21,12,21,
        519,9,21,1,21,1,21,5,21,523,8,21,10,21,12,21,526,9,21,1,21,1,21,3,21,530,
        8,21,1,22,1,22,1,22,5,22,535,8,22,10,22,12,22,538,9,22,1,22,5,22,541,8,
        22,10,22,12,22,544,9,22,1,23,1,23,3,23,548,8,23,1,24,5,24,551,8,24,10,
        24,12,24,554,9,24,1,24,1,24,4,24,558,8,24,11,24,12,24,559,1,24,1,24,5,
        24,564,8,24,10,24,12,24,567,9,24,1,24,5,24,570,8,24,10,24,12,24,573,9,
        24,1,24,1,24,1,25,1,25,1,25,1,25,1,25,1,25,1,25,1,25,1,25,3,25,586,8,25,
        1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,
        1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,
        1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,1,26,
        1,26,3,26,631,8,26,1,27,1,27,1,27,1,27,1,27,1,27,1,27,1,27,1,27,5,27,642,
        8,27,10,27,12,27,645,9,27,1,27,1,27,1,28,1,28,1,28,1,28,1,28,1,28,1,28,
        1,28,3,28,657,8,28,1,29,3,29,660,8,29,1,29,1,29,3,29,664,8,29,1,30,1,30,
        3,30,668,8,30,1,31,1,31,1,31,1,32,5,32,674,8,32,10,32,12,32,677,9,32,1,
        32,1,32,4,32,681,8,32,11,32,12,32,682,1,32,1,32,5,32,687,8,32,10,32,12,
        32,690,9,32,1,32,5,32,693,8,32,10,32,12,32,696,9,32,1,32,1,32,1,33,1,33,
        1,33,3,33,703,8,33,1,34,1,34,1,34,3,34,708,8,34,1,34,5,34,711,8,34,10,
        34,12,34,714,9,34,1,34,1,34,1,35,1,35,1,35,3,35,721,8,35,1,35,5,35,724,
        8,35,10,35,12,35,727,9,35,1,35,1,35,1,36,1,36,1,36,3,36,734,8,36,1,36,
        5,36,737,8,36,10,36,12,36,740,9,36,1,36,1,36,1,37,1,37,1,37,1,37,5,37,
        748,8,37,10,37,12,37,751,9,37,1,37,1,37,1,38,1,38,1,39,5,39,758,8,39,10,
        39,12,39,761,9,39,1,39,5,39,764,8,39,10,39,12,39,767,9,39,1,39,5,39,770,
        8,39,10,39,12,39,773,9,39,1,39,3,39,776,8,39,1,40,1,40,3,40,780,8,40,1,
        41,1,41,1,41,1,41,1,41,1,41,1,41,1,41,1,41,1,41,1,41,1,41,1,41,3,41,795,
        8,41,1,42,1,42,1,42,1,42,1,42,1,43,1,43,1,43,1,43,1,44,1,44,3,44,808,8,
        44,1,45,1,45,1,46,1,46,1,46,1,46,1,46,5,46,817,8,46,10,46,12,46,820,9,
        46,1,46,3,46,823,8,46,1,47,1,47,1,47,1,47,1,47,1,47,3,47,831,8,47,1,48,
        1,48,1,49,1,49,1,49,1,49,1,49,1,49,3,49,841,8,49,1,50,1,50,4,50,845,8,
        50,11,50,12,50,846,1,50,1,50,4,50,851,8,50,11,50,12,50,852,1,50,1,50,5,
        50,857,8,50,10,50,12,50,860,9,50,3,50,862,8,50,1,51,1,51,1,51,1,51,1,51,
        1,51,1,51,1,51,3,51,872,8,51,1,51,4,51,875,8,51,11,51,12,51,876,1,51,1,
        51,4,51,881,8,51,11,51,12,51,882,5,51,885,8,51,10,51,12,51,888,9,51,1,
        51,1,51,3,51,892,8,51,1,52,1,52,1,52,4,52,897,8,52,11,52,12,52,898,1,52,
        1,52,4,52,903,8,52,11,52,12,52,904,5,52,907,8,52,10,52,12,52,910,9,52,
        1,52,1,52,3,52,914,8,52,1,52,1,52,4,52,918,8,52,11,52,12,52,919,1,52,1,
        52,4,52,924,8,52,11,52,12,52,925,5,52,928,8,52,10,52,12,52,931,9,52,1,
        52,1,52,1,52,3,52,936,8,52,1,53,1,53,1,53,1,54,1,54,1,54,1,55,1,55,3,55,
        946,8,55,1,56,1,56,1,57,1,57,3,57,952,8,57,1,58,1,58,1,58,1,58,5,58,958,
        8,58,10,58,12,58,961,9,58,1,58,1,58,1,59,1,59,3,59,967,8,59,1,60,1,60,
        1,60,1,60,5,60,973,8,60,10,60,12,60,976,9,60,1,61,1,61,1,61,1,61,5,61,
        982,8,61,10,61,12,61,985,9,61,1,62,1,62,1,62,1,62,5,62,991,8,62,10,62,
        12,62,994,9,62,1,63,1,63,1,64,1,64,1,64,3,64,1001,8,64,1,65,1,65,1,65,
        1,65,5,65,1007,8,65,10,65,12,65,1010,9,65,1,65,1,65,1,66,1,66,1,66,1,66,
        5,66,1018,8,66,10,66,12,66,1021,9,66,3,66,1023,8,66,1,66,1,66,1,67,1,67,
        1,67,1,67,1,67,3,67,1032,8,67,1,68,1,68,1,69,1,69,1,69,5,69,1039,8,69,
        10,69,12,69,1042,9,69,1,70,1,70,1,70,5,70,1047,8,70,10,70,12,70,1050,9,
        70,1,71,1,71,1,71,5,71,1055,8,71,10,71,12,71,1058,9,71,1,72,1,72,1,72,
        5,72,1063,8,72,10,72,12,72,1066,9,72,1,73,1,73,1,73,5,73,1071,8,73,10,
        73,12,73,1074,9,73,1,74,1,74,1,74,5,74,1079,8,74,10,74,12,74,1082,9,74,
        1,75,1,75,1,75,5,75,1087,8,75,10,75,12,75,1090,9,75,1,76,1,76,1,76,5,76,
        1095,8,76,10,76,12,76,1098,9,76,1,77,1,77,1,77,5,77,1103,8,77,10,77,12,
        77,1106,9,77,1,78,1,78,1,78,5,78,1111,8,78,10,78,12,78,1114,9,78,1,79,
        1,79,1,79,5,79,1119,8,79,10,79,12,79,1122,9,79,1,80,1,80,1,80,3,80,1127,
        8,80,1,81,1,81,1,81,3,81,1132,8,81,1,82,1,82,1,82,3,82,1137,8,82,1,82,
        1,82,1,82,1,82,1,82,1,82,1,82,1,82,3,82,1147,8,82,1,82,1,82,1,82,1,82,
        1,82,1,82,3,82,1155,8,82,1,83,1,83,1,83,1,83,3,83,1161,8,83,1,84,1,84,
        1,85,1,85,1,86,1,86,1,87,4,87,1170,8,87,11,87,12,87,1171,1,87,3,87,1175,
        8,87,1,87,0,0,88,0,2,4,6,8,10,12,14,16,18,20,22,24,26,28,30,32,34,36,38,
        40,42,44,46,48,50,52,54,56,58,60,62,64,66,68,70,72,74,76,78,80,82,84,86,
        88,90,92,94,96,98,100,102,104,106,108,110,112,114,116,118,120,122,124,
        126,128,130,132,134,136,138,140,142,144,146,148,150,152,154,156,158,160,
        162,164,166,168,170,172,174,0,17,2,0,58,58,113,113,1,0,23,24,1,0,69,74,
        1,0,88,89,1,0,90,91,2,0,88,89,94,94,2,0,14,14,76,76,1,0,25,27,1,0,60,68,
        2,0,56,56,58,58,1,0,69,70,1,0,71,75,1,0,77,78,3,0,47,47,84,84,90,92,3,
        0,82,83,88,89,94,94,3,0,48,49,100,100,102,104,2,0,5,8,105,106,1261,0,179,
        1,0,0,0,2,198,1,0,0,0,4,219,1,0,0,0,6,221,1,0,0,0,8,234,1,0,0,0,10,297,
        1,0,0,0,12,299,1,0,0,0,14,317,1,0,0,0,16,331,1,0,0,0,18,335,1,0,0,0,20,
        337,1,0,0,0,22,351,1,0,0,0,24,365,1,0,0,0,26,376,1,0,0,0,28,390,1,0,0,
        0,30,413,1,0,0,0,32,415,1,0,0,0,34,426,1,0,0,0,36,466,1,0,0,0,38,468,1,
        0,0,0,40,487,1,0,0,0,42,529,1,0,0,0,44,531,1,0,0,0,46,547,1,0,0,0,48,552,
        1,0,0,0,50,585,1,0,0,0,52,630,1,0,0,0,54,632,1,0,0,0,56,648,1,0,0,0,58,
        663,1,0,0,0,60,667,1,0,0,0,62,669,1,0,0,0,64,675,1,0,0,0,66,702,1,0,0,
        0,68,704,1,0,0,0,70,717,1,0,0,0,72,730,1,0,0,0,74,743,1,0,0,0,76,754,1,
        0,0,0,78,765,1,0,0,0,80,777,1,0,0,0,82,794,1,0,0,0,84,796,1,0,0,0,86,801,
        1,0,0,0,88,805,1,0,0,0,90,809,1,0,0,0,92,811,1,0,0,0,94,830,1,0,0,0,96,
        832,1,0,0,0,98,834,1,0,0,0,100,861,1,0,0,0,102,863,1,0,0,0,104,935,1,0,
        0,0,106,937,1,0,0,0,108,940,1,0,0,0,110,943,1,0,0,0,112,947,1,0,0,0,114,
        949,1,0,0,0,116,953,1,0,0,0,118,966,1,0,0,0,120,968,1,0,0,0,122,977,1,
        0,0,0,124,986,1,0,0,0,126,995,1,0,0,0,128,1000,1,0,0,0,130,1002,1,0,0,
        0,132,1013,1,0,0,0,134,1031,1,0,0,0,136,1033,1,0,0,0,138,1035,1,0,0,0,
        140,1043,1,0,0,0,142,1051,1,0,0,0,144,1059,1,0,0,0,146,1067,1,0,0,0,148,
        1075,1,0,0,0,150,1083,1,0,0,0,152,1091,1,0,0,0,154,1099,1,0,0,0,156,1107,
        1,0,0,0,158,1115,1,0,0,0,160,1123,1,0,0,0,162,1131,1,0,0,0,164,1154,1,
        0,0,0,166,1160,1,0,0,0,168,1162,1,0,0,0,170,1164,1,0,0,0,172,1166,1,0,
        0,0,174,1174,1,0,0,0,176,178,3,2,1,0,177,176,1,0,0,0,178,181,1,0,0,0,179,
        177,1,0,0,0,179,180,1,0,0,0,180,190,1,0,0,0,181,179,1,0,0,0,182,184,3,
        4,2,0,183,185,3,2,1,0,184,183,1,0,0,0,185,186,1,0,0,0,186,184,1,0,0,0,
        186,187,1,0,0,0,187,189,1,0,0,0,188,182,1,0,0,0,189,192,1,0,0,0,190,188,
        1,0,0,0,190,191,1,0,0,0,191,194,1,0,0,0,192,190,1,0,0,0,193,195,3,4,2,
        0,194,193,1,0,0,0,194,195,1,0,0,0,195,196,1,0,0,0,196,197,5,0,0,1,197,
        1,1,0,0,0,198,199,7,0,0,0,199,3,1,0,0,0,200,201,5,1,0,0,201,202,3,172,
        86,0,202,203,5,12,0,0,203,204,5,104,0,0,204,220,1,0,0,0,205,220,3,54,27,
        0,206,220,3,6,3,0,207,220,3,8,4,0,208,220,3,10,5,0,209,210,7,1,0,0,210,
        211,3,172,86,0,211,212,5,68,0,0,212,213,3,18,9,0,213,220,1,0,0,0,214,215,
        3,172,86,0,215,216,5,68,0,0,216,217,3,18,9,0,217,220,1,0,0,0,218,220,3,
        18,9,0,219,200,1,0,0,0,219,205,1,0,0,0,219,206,1,0,0,0,219,207,1,0,0,0,
        219,208,1,0,0,0,219,209,1,0,0,0,219,214,1,0,0,0,219,218,1,0,0,0,220,5,
        1,0,0,0,221,222,5,5,0,0,222,223,3,172,86,0,223,224,5,14,0,0,224,225,3,
        172,86,0,225,229,5,6,0,0,226,228,5,113,0,0,227,226,1,0,0,0,228,231,1,0,
        0,0,229,227,1,0,0,0,229,230,1,0,0,0,230,232,1,0,0,0,231,229,1,0,0,0,232,
        233,3,18,9,0,233,7,1,0,0,0,234,235,5,7,0,0,235,236,3,172,86,0,236,237,
        5,3,0,0,237,238,3,172,86,0,238,242,5,68,0,0,239,241,5,113,0,0,240,239,
        1,0,0,0,241,244,1,0,0,0,242,240,1,0,0,0,242,243,1,0,0,0,243,245,1,0,0,
        0,244,242,1,0,0,0,245,260,3,18,9,0,246,248,5,113,0,0,247,246,1,0,0,0,248,
        251,1,0,0,0,249,247,1,0,0,0,249,250,1,0,0,0,250,252,1,0,0,0,251,249,1,
        0,0,0,252,256,5,8,0,0,253,255,5,113,0,0,254,253,1,0,0,0,255,258,1,0,0,
        0,256,254,1,0,0,0,256,257,1,0,0,0,257,259,1,0,0,0,258,256,1,0,0,0,259,
        261,3,18,9,0,260,249,1,0,0,0,260,261,1,0,0,0,261,9,1,0,0,0,262,263,5,2,
        0,0,263,265,3,172,86,0,264,266,3,12,6,0,265,264,1,0,0,0,266,267,1,0,0,
        0,267,265,1,0,0,0,267,268,1,0,0,0,268,269,1,0,0,0,269,270,5,3,0,0,270,
        271,3,172,86,0,271,275,5,68,0,0,272,274,5,113,0,0,273,272,1,0,0,0,274,
        277,1,0,0,0,275,273,1,0,0,0,275,276,1,0,0,0,276,278,1,0,0,0,277,275,1,
        0,0,0,278,279,3,18,9,0,279,298,1,0,0,0,280,281,5,2,0,0,281,282,3,172,86,
        0,282,283,5,14,0,0,283,286,3,172,86,0,284,285,5,3,0,0,285,287,3,172,86,
        0,286,284,1,0,0,0,286,287,1,0,0,0,287,288,1,0,0,0,288,292,5,68,0,0,289,
        291,5,113,0,0,290,289,1,0,0,0,291,294,1,0,0,0,292,290,1,0,0,0,292,293,
        1,0,0,0,293,295,1,0,0,0,294,292,1,0,0,0,295,296,3,18,9,0,296,298,1,0,0,
        0,297,262,1,0,0,0,297,280,1,0,0,0,298,11,1,0,0,0,299,303,5,50,0,0,300,
        302,5,113,0,0,301,300,1,0,0,0,302,305,1,0,0,0,303,301,1,0,0,0,303,304,
        1,0,0,0,304,307,1,0,0,0,305,303,1,0,0,0,306,308,3,14,7,0,307,306,1,0,0,
        0,307,308,1,0,0,0,308,312,1,0,0,0,309,311,5,113,0,0,310,309,1,0,0,0,311,
        314,1,0,0,0,312,310,1,0,0,0,312,313,1,0,0,0,313,315,1,0,0,0,314,312,1,
        0,0,0,315,316,5,51,0,0,316,13,1,0,0,0,317,328,3,16,8,0,318,322,5,56,0,
        0,319,321,5,113,0,0,320,319,1,0,0,0,321,324,1,0,0,0,322,320,1,0,0,0,322,
        323,1,0,0,0,323,325,1,0,0,0,324,322,1,0,0,0,325,327,3,16,8,0,326,318,1,
        0,0,0,327,330,1,0,0,0,328,326,1,0,0,0,328,329,1,0,0,0,329,15,1,0,0,0,330,
        328,1,0,0,0,331,332,3,172,86,0,332,333,5,57,0,0,333,334,3,172,86,0,334,
        17,1,0,0,0,335,336,3,20,10,0,336,19,1,0,0,0,337,348,3,22,11,0,338,342,
        5,80,0,0,339,341,5,113,0,0,340,339,1,0,0,0,341,344,1,0,0,0,342,340,1,0,
        0,0,342,343,1,0,0,0,343,345,1,0,0,0,344,342,1,0,0,0,345,347,3,22,11,0,
        346,338,1,0,0,0,347,350,1,0,0,0,348,346,1,0,0,0,348,349,1,0,0,0,349,21,
        1,0,0,0,350,348,1,0,0,0,351,362,3,24,12,0,352,356,5,79,0,0,353,355,5,113,
        0,0,354,353,1,0,0,0,355,358,1,0,0,0,356,354,1,0,0,0,356,357,1,0,0,0,357,
        359,1,0,0,0,358,356,1,0,0,0,359,361,3,24,12,0,360,352,1,0,0,0,361,364,
        1,0,0,0,362,360,1,0,0,0,362,363,1,0,0,0,363,23,1,0,0,0,364,362,1,0,0,0,
        365,374,3,26,13,0,366,370,7,2,0,0,367,369,5,113,0,0,368,367,1,0,0,0,369,
        372,1,0,0,0,370,368,1,0,0,0,370,371,1,0,0,0,371,373,1,0,0,0,372,370,1,
        0,0,0,373,375,3,26,13,0,374,366,1,0,0,0,374,375,1,0,0,0,375,25,1,0,0,0,
        376,387,3,28,14,0,377,381,7,3,0,0,378,380,5,113,0,0,379,378,1,0,0,0,380,
        383,1,0,0,0,381,379,1,0,0,0,381,382,1,0,0,0,382,384,1,0,0,0,383,381,1,
        0,0,0,384,386,3,28,14,0,385,377,1,0,0,0,386,389,1,0,0,0,387,385,1,0,0,
        0,387,388,1,0,0,0,388,27,1,0,0,0,389,387,1,0,0,0,390,401,3,30,15,0,391,
        395,7,4,0,0,392,394,5,113,0,0,393,392,1,0,0,0,394,397,1,0,0,0,395,393,
        1,0,0,0,395,396,1,0,0,0,396,398,1,0,0,0,397,395,1,0,0,0,398,400,3,30,15,
        0,399,391,1,0,0,0,400,403,1,0,0,0,401,399,1,0,0,0,401,402,1,0,0,0,402,
        29,1,0,0,0,403,401,1,0,0,0,404,408,7,5,0,0,405,407,5,113,0,0,406,405,1,
        0,0,0,407,410,1,0,0,0,408,406,1,0,0,0,408,409,1,0,0,0,409,411,1,0,0,0,
        410,408,1,0,0,0,411,414,3,30,15,0,412,414,3,32,16,0,413,404,1,0,0,0,413,
        412,1,0,0,0,414,31,1,0,0,0,415,424,3,34,17,0,416,420,5,93,0,0,417,419,
        5,113,0,0,418,417,1,0,0,0,419,422,1,0,0,0,420,418,1,0,0,0,420,421,1,0,
        0,0,421,423,1,0,0,0,422,420,1,0,0,0,423,425,3,30,15,0,424,416,1,0,0,0,
        424,425,1,0,0,0,425,33,1,0,0,0,426,430,3,42,21,0,427,429,3,36,18,0,428,
        427,1,0,0,0,429,432,1,0,0,0,430,428,1,0,0,0,430,431,1,0,0,0,431,35,1,0,
        0,0,432,430,1,0,0,0,433,437,5,50,0,0,434,436,5,113,0,0,435,434,1,0,0,0,
        436,439,1,0,0,0,437,435,1,0,0,0,437,438,1,0,0,0,438,441,1,0,0,0,439,437,
        1,0,0,0,440,442,3,38,19,0,441,440,1,0,0,0,441,442,1,0,0,0,442,446,1,0,
        0,0,443,445,5,113,0,0,444,443,1,0,0,0,445,448,1,0,0,0,446,444,1,0,0,0,
        446,447,1,0,0,0,447,449,1,0,0,0,448,446,1,0,0,0,449,467,5,51,0,0,450,454,
        5,52,0,0,451,453,5,113,0,0,452,451,1,0,0,0,453,456,1,0,0,0,454,452,1,0,
        0,0,454,455,1,0,0,0,455,457,1,0,0,0,456,454,1,0,0,0,457,461,3,18,9,0,458,
        460,5,113,0,0,459,458,1,0,0,0,460,463,1,0,0,0,461,459,1,0,0,0,461,462,
        1,0,0,0,462,464,1,0,0,0,463,461,1,0,0,0,464,465,5,53,0,0,465,467,1,0,0,
        0,466,433,1,0,0,0,466,450,1,0,0,0,467,37,1,0,0,0,468,479,3,40,20,0,469,
        473,5,56,0,0,470,472,5,113,0,0,471,470,1,0,0,0,472,475,1,0,0,0,473,471,
        1,0,0,0,473,474,1,0,0,0,474,476,1,0,0,0,475,473,1,0,0,0,476,478,3,40,20,
        0,477,469,1,0,0,0,478,481,1,0,0,0,479,477,1,0,0,0,479,480,1,0,0,0,480,
        39,1,0,0,0,481,479,1,0,0,0,482,485,3,172,86,0,483,485,5,34,0,0,484,482,
        1,0,0,0,484,483,1,0,0,0,485,486,1,0,0,0,486,488,5,68,0,0,487,484,1,0,0,
        0,487,488,1,0,0,0,488,489,1,0,0,0,489,490,3,18,9,0,490,41,1,0,0,0,491,
        530,5,104,0,0,492,530,5,103,0,0,493,530,5,48,0,0,494,530,5,49,0,0,495,
        530,3,46,23,0,496,500,5,52,0,0,497,499,5,113,0,0,498,497,1,0,0,0,499,502,
        1,0,0,0,500,498,1,0,0,0,500,501,1,0,0,0,501,504,1,0,0,0,502,500,1,0,0,
        0,503,505,3,44,22,0,504,503,1,0,0,0,504,505,1,0,0,0,505,509,1,0,0,0,506,
        508,5,113,0,0,507,506,1,0,0,0,508,511,1,0,0,0,509,507,1,0,0,0,509,510,
        1,0,0,0,510,512,1,0,0,0,511,509,1,0,0,0,512,530,5,53,0,0,513,517,5,50,
        0,0,514,516,5,113,0,0,515,514,1,0,0,0,516,519,1,0,0,0,517,515,1,0,0,0,
        517,518,1,0,0,0,518,520,1,0,0,0,519,517,1,0,0,0,520,524,3,18,9,0,521,523,
        5,113,0,0,522,521,1,0,0,0,523,526,1,0,0,0,524,522,1,0,0,0,524,525,1,0,
        0,0,525,527,1,0,0,0,526,524,1,0,0,0,527,528,5,51,0,0,528,530,1,0,0,0,529,
        491,1,0,0,0,529,492,1,0,0,0,529,493,1,0,0,0,529,494,1,0,0,0,529,495,1,
        0,0,0,529,496,1,0,0,0,529,513,1,0,0,0,530,43,1,0,0,0,531,542,3,18,9,0,
        532,536,5,56,0,0,533,535,5,113,0,0,534,533,1,0,0,0,535,538,1,0,0,0,536,
        534,1,0,0,0,536,537,1,0,0,0,537,539,1,0,0,0,538,536,1,0,0,0,539,541,3,
        18,9,0,540,532,1,0,0,0,541,544,1,0,0,0,542,540,1,0,0,0,542,543,1,0,0,0,
        543,45,1,0,0,0,544,542,1,0,0,0,545,548,3,172,86,0,546,548,5,9,0,0,547,
        545,1,0,0,0,547,546,1,0,0,0,548,47,1,0,0,0,549,551,3,174,87,0,550,549,
        1,0,0,0,551,554,1,0,0,0,552,550,1,0,0,0,552,553,1,0,0,0,553,555,1,0,0,
        0,554,552,1,0,0,0,555,565,3,50,25,0,556,558,3,174,87,0,557,556,1,0,0,0,
        558,559,1,0,0,0,559,557,1,0,0,0,559,560,1,0,0,0,560,561,1,0,0,0,561,562,
        3,50,25,0,562,564,1,0,0,0,563,557,1,0,0,0,564,567,1,0,0,0,565,563,1,0,
        0,0,565,566,1,0,0,0,566,571,1,0,0,0,567,565,1,0,0,0,568,570,3,174,87,0,
        569,568,1,0,0,0,570,573,1,0,0,0,571,569,1,0,0,0,571,572,1,0,0,0,572,574,
        1,0,0,0,573,571,1,0,0,0,574,575,5,0,0,1,575,49,1,0,0,0,576,586,3,52,26,
        0,577,578,5,23,0,0,578,579,3,172,86,0,579,580,5,68,0,0,580,581,3,136,68,
        0,581,586,1,0,0,0,582,583,5,57,0,0,583,584,5,19,0,0,584,586,3,136,68,0,
        585,576,1,0,0,0,585,577,1,0,0,0,585,582,1,0,0,0,586,51,1,0,0,0,587,588,
        5,1,0,0,588,589,3,172,86,0,589,590,5,12,0,0,590,591,3,60,30,0,591,631,
        1,0,0,0,592,631,3,54,27,0,593,594,5,13,0,0,594,595,3,172,86,0,595,596,
        7,6,0,0,596,597,3,172,86,0,597,631,1,0,0,0,598,599,5,15,0,0,599,600,3,
        172,86,0,600,601,5,14,0,0,601,602,3,172,86,0,602,631,1,0,0,0,603,604,5,
        16,0,0,604,605,3,172,86,0,605,606,5,20,0,0,606,607,3,172,86,0,607,631,
        1,0,0,0,608,609,5,17,0,0,609,610,3,172,86,0,610,611,5,20,0,0,611,612,3,
        172,86,0,612,631,1,0,0,0,613,614,5,18,0,0,614,615,3,172,86,0,615,616,5,
        19,0,0,616,617,5,50,0,0,617,618,5,104,0,0,618,619,5,56,0,0,619,620,5,104,
        0,0,620,621,5,51,0,0,621,622,5,20,0,0,622,623,3,172,86,0,623,631,1,0,0,
        0,624,625,5,21,0,0,625,626,5,22,0,0,626,627,3,172,86,0,627,628,5,14,0,
        0,628,629,3,172,86,0,629,631,1,0,0,0,630,587,1,0,0,0,630,592,1,0,0,0,630,
        593,1,0,0,0,630,598,1,0,0,0,630,603,1,0,0,0,630,608,1,0,0,0,630,613,1,
        0,0,0,630,624,1,0,0,0,631,53,1,0,0,0,632,633,5,4,0,0,633,634,3,172,86,
        0,634,635,5,14,0,0,635,636,3,172,86,0,636,637,5,9,0,0,637,638,5,50,0,0,
        638,643,3,56,28,0,639,640,5,56,0,0,640,642,3,56,28,0,641,639,1,0,0,0,642,
        645,1,0,0,0,643,641,1,0,0,0,643,644,1,0,0,0,644,646,1,0,0,0,645,643,1,
        0,0,0,646,647,5,51,0,0,647,55,1,0,0,0,648,656,3,172,86,0,649,650,5,10,
        0,0,650,651,5,50,0,0,651,652,3,58,29,0,652,653,5,56,0,0,653,654,3,58,29,
        0,654,655,5,51,0,0,655,657,1,0,0,0,656,649,1,0,0,0,656,657,1,0,0,0,657,
        57,1,0,0,0,658,660,7,3,0,0,659,658,1,0,0,0,659,660,1,0,0,0,660,661,1,0,
        0,0,661,664,5,11,0,0,662,664,3,26,13,0,663,659,1,0,0,0,663,662,1,0,0,0,
        664,59,1,0,0,0,665,668,5,104,0,0,666,668,3,172,86,0,667,665,1,0,0,0,667,
        666,1,0,0,0,668,61,1,0,0,0,669,670,3,136,68,0,670,671,5,0,0,1,671,63,1,
        0,0,0,672,674,3,174,87,0,673,672,1,0,0,0,674,677,1,0,0,0,675,673,1,0,0,
        0,675,676,1,0,0,0,676,678,1,0,0,0,677,675,1,0,0,0,678,688,3,66,33,0,679,
        681,3,174,87,0,680,679,1,0,0,0,681,682,1,0,0,0,682,680,1,0,0,0,682,683,
        1,0,0,0,683,684,1,0,0,0,684,685,3,66,33,0,685,687,1,0,0,0,686,680,1,0,
        0,0,687,690,1,0,0,0,688,686,1,0,0,0,688,689,1,0,0,0,689,694,1,0,0,0,690,
        688,1,0,0,0,691,693,3,174,87,0,692,691,1,0,0,0,693,696,1,0,0,0,694,692,
        1,0,0,0,694,695,1,0,0,0,695,697,1,0,0,0,696,694,1,0,0,0,697,698,5,0,0,
        1,698,65,1,0,0,0,699,703,3,68,34,0,700,703,3,70,35,0,701,703,3,72,36,0,
        702,699,1,0,0,0,702,700,1,0,0,0,702,701,1,0,0,0,703,67,1,0,0,0,704,705,
        5,25,0,0,705,707,3,172,86,0,706,708,3,74,37,0,707,706,1,0,0,0,707,708,
        1,0,0,0,708,712,1,0,0,0,709,711,3,174,87,0,710,709,1,0,0,0,711,714,1,0,
        0,0,712,710,1,0,0,0,712,713,1,0,0,0,713,715,1,0,0,0,714,712,1,0,0,0,715,
        716,3,78,39,0,716,69,1,0,0,0,717,718,5,26,0,0,718,720,3,172,86,0,719,721,
        3,74,37,0,720,719,1,0,0,0,720,721,1,0,0,0,721,725,1,0,0,0,722,724,3,174,
        87,0,723,722,1,0,0,0,724,727,1,0,0,0,725,723,1,0,0,0,725,726,1,0,0,0,726,
        728,1,0,0,0,727,725,1,0,0,0,728,729,3,78,39,0,729,71,1,0,0,0,730,731,5,
        27,0,0,731,733,3,172,86,0,732,734,3,74,37,0,733,732,1,0,0,0,733,734,1,
        0,0,0,734,738,1,0,0,0,735,737,3,174,87,0,736,735,1,0,0,0,737,740,1,0,0,
        0,738,736,1,0,0,0,738,739,1,0,0,0,739,741,1,0,0,0,740,738,1,0,0,0,741,
        742,3,78,39,0,742,73,1,0,0,0,743,744,5,50,0,0,744,749,3,76,38,0,745,746,
        5,56,0,0,746,748,3,76,38,0,747,745,1,0,0,0,748,751,1,0,0,0,749,747,1,0,
        0,0,749,750,1,0,0,0,750,752,1,0,0,0,751,749,1,0,0,0,752,753,5,51,0,0,753,
        75,1,0,0,0,754,755,3,170,85,0,755,77,1,0,0,0,756,758,3,174,87,0,757,756,
        1,0,0,0,758,761,1,0,0,0,759,757,1,0,0,0,759,760,1,0,0,0,760,762,1,0,0,
        0,761,759,1,0,0,0,762,764,3,82,41,0,763,759,1,0,0,0,764,767,1,0,0,0,765,
        763,1,0,0,0,765,766,1,0,0,0,766,771,1,0,0,0,767,765,1,0,0,0,768,770,3,
        174,87,0,769,768,1,0,0,0,770,773,1,0,0,0,771,769,1,0,0,0,771,772,1,0,0,
        0,772,775,1,0,0,0,773,771,1,0,0,0,774,776,3,80,40,0,775,774,1,0,0,0,775,
        776,1,0,0,0,776,79,1,0,0,0,777,779,5,28,0,0,778,780,7,7,0,0,779,778,1,
        0,0,0,779,780,1,0,0,0,780,81,1,0,0,0,781,795,3,84,42,0,782,795,3,86,43,
        0,783,795,3,92,46,0,784,795,3,98,49,0,785,795,3,102,51,0,786,795,3,104,
        52,0,787,795,3,106,53,0,788,795,3,108,54,0,789,795,3,110,55,0,790,795,
        3,112,56,0,791,795,3,120,60,0,792,795,3,122,61,0,793,795,3,124,62,0,794,
        781,1,0,0,0,794,782,1,0,0,0,794,783,1,0,0,0,794,784,1,0,0,0,794,785,1,
        0,0,0,794,786,1,0,0,0,794,787,1,0,0,0,794,788,1,0,0,0,794,789,1,0,0,0,
        794,790,1,0,0,0,794,791,1,0,0,0,794,792,1,0,0,0,794,793,1,0,0,0,795,83,
        1,0,0,0,796,797,7,1,0,0,797,798,3,172,86,0,798,799,5,68,0,0,799,800,3,
        136,68,0,800,85,1,0,0,0,801,802,3,88,44,0,802,803,3,90,45,0,803,804,3,
        136,68,0,804,87,1,0,0,0,805,807,3,170,85,0,806,808,3,130,65,0,807,806,
        1,0,0,0,807,808,1,0,0,0,808,89,1,0,0,0,809,810,7,8,0,0,810,91,1,0,0,0,
        811,812,5,42,0,0,812,818,3,94,47,0,813,814,3,96,48,0,814,815,3,94,47,0,
        815,817,1,0,0,0,816,813,1,0,0,0,817,820,1,0,0,0,818,816,1,0,0,0,818,819,
        1,0,0,0,819,822,1,0,0,0,820,818,1,0,0,0,821,823,3,96,48,0,822,821,1,0,
        0,0,822,823,1,0,0,0,823,93,1,0,0,0,824,831,3,136,68,0,825,826,5,46,0,0,
        826,827,5,50,0,0,827,828,3,136,68,0,828,829,5,51,0,0,829,831,1,0,0,0,830,
        824,1,0,0,0,830,825,1,0,0,0,831,95,1,0,0,0,832,833,7,9,0,0,833,97,1,0,
        0,0,834,835,5,29,0,0,835,836,3,136,68,0,836,837,5,30,0,0,837,840,3,100,
        50,0,838,839,5,31,0,0,839,841,3,100,50,0,840,838,1,0,0,0,840,841,1,0,0,
        0,841,99,1,0,0,0,842,862,3,82,41,0,843,845,3,174,87,0,844,843,1,0,0,0,
        845,846,1,0,0,0,846,844,1,0,0,0,846,847,1,0,0,0,847,848,1,0,0,0,848,858,
        3,82,41,0,849,851,3,174,87,0,850,849,1,0,0,0,851,852,1,0,0,0,852,850,1,
        0,0,0,852,853,1,0,0,0,853,854,1,0,0,0,854,855,3,82,41,0,855,857,1,0,0,
        0,856,850,1,0,0,0,857,860,1,0,0,0,858,856,1,0,0,0,858,859,1,0,0,0,859,
        862,1,0,0,0,860,858,1,0,0,0,861,842,1,0,0,0,861,844,1,0,0,0,862,101,1,
        0,0,0,863,864,5,32,0,0,864,865,3,170,85,0,865,866,5,68,0,0,866,867,3,136,
        68,0,867,868,5,33,0,0,868,871,3,136,68,0,869,870,5,34,0,0,870,872,3,136,
        68,0,871,869,1,0,0,0,871,872,1,0,0,0,872,874,1,0,0,0,873,875,3,174,87,
        0,874,873,1,0,0,0,875,876,1,0,0,0,876,874,1,0,0,0,876,877,1,0,0,0,877,
        886,1,0,0,0,878,880,3,82,41,0,879,881,3,174,87,0,880,879,1,0,0,0,881,882,
        1,0,0,0,882,880,1,0,0,0,882,883,1,0,0,0,883,885,1,0,0,0,884,878,1,0,0,
        0,885,888,1,0,0,0,886,884,1,0,0,0,886,887,1,0,0,0,887,889,1,0,0,0,888,
        886,1,0,0,0,889,891,5,35,0,0,890,892,3,170,85,0,891,890,1,0,0,0,891,892,
        1,0,0,0,892,103,1,0,0,0,893,894,5,36,0,0,894,896,3,136,68,0,895,897,3,
        174,87,0,896,895,1,0,0,0,897,898,1,0,0,0,898,896,1,0,0,0,898,899,1,0,0,
        0,899,908,1,0,0,0,900,902,3,82,41,0,901,903,3,174,87,0,902,901,1,0,0,0,
        903,904,1,0,0,0,904,902,1,0,0,0,904,905,1,0,0,0,905,907,1,0,0,0,906,900,
        1,0,0,0,907,910,1,0,0,0,908,906,1,0,0,0,908,909,1,0,0,0,909,913,1,0,0,
        0,910,908,1,0,0,0,911,912,5,38,0,0,912,914,3,136,68,0,913,911,1,0,0,0,
        913,914,1,0,0,0,914,936,1,0,0,0,915,917,5,37,0,0,916,918,3,174,87,0,917,
        916,1,0,0,0,918,919,1,0,0,0,919,917,1,0,0,0,919,920,1,0,0,0,920,929,1,
        0,0,0,921,923,3,82,41,0,922,924,3,174,87,0,923,922,1,0,0,0,924,925,1,0,
        0,0,925,923,1,0,0,0,925,926,1,0,0,0,926,928,1,0,0,0,927,921,1,0,0,0,928,
        931,1,0,0,0,929,927,1,0,0,0,929,930,1,0,0,0,930,932,1,0,0,0,931,929,1,
        0,0,0,932,933,5,38,0,0,933,934,3,136,68,0,934,936,1,0,0,0,935,893,1,0,
        0,0,935,915,1,0,0,0,936,105,1,0,0,0,937,938,5,39,0,0,938,939,3,128,64,
        0,939,107,1,0,0,0,940,941,5,40,0,0,941,942,3,128,64,0,942,109,1,0,0,0,
        943,945,5,41,0,0,944,946,3,136,68,0,945,944,1,0,0,0,945,946,1,0,0,0,946,
        111,1,0,0,0,947,948,3,114,57,0,948,113,1,0,0,0,949,951,3,172,86,0,950,
        952,3,116,58,0,951,950,1,0,0,0,951,952,1,0,0,0,952,115,1,0,0,0,953,954,
        5,50,0,0,954,959,3,118,59,0,955,956,5,56,0,0,956,958,3,118,59,0,957,955,
        1,0,0,0,958,961,1,0,0,0,959,957,1,0,0,0,959,960,1,0,0,0,960,962,1,0,0,
        0,961,959,1,0,0,0,962,963,5,51,0,0,963,117,1,0,0,0,964,967,3,136,68,0,
        965,967,3,132,66,0,966,964,1,0,0,0,966,965,1,0,0,0,967,119,1,0,0,0,968,
        969,5,43,0,0,969,974,3,126,63,0,970,971,5,56,0,0,971,973,3,126,63,0,972,
        970,1,0,0,0,973,976,1,0,0,0,974,972,1,0,0,0,974,975,1,0,0,0,975,121,1,
        0,0,0,976,974,1,0,0,0,977,978,5,44,0,0,978,983,3,126,63,0,979,980,5,56,
        0,0,980,982,3,126,63,0,981,979,1,0,0,0,982,985,1,0,0,0,983,981,1,0,0,0,
        983,984,1,0,0,0,984,123,1,0,0,0,985,983,1,0,0,0,986,987,5,45,0,0,987,992,
        3,136,68,0,988,989,5,56,0,0,989,991,3,136,68,0,990,988,1,0,0,0,991,994,
        1,0,0,0,992,990,1,0,0,0,992,993,1,0,0,0,993,125,1,0,0,0,994,992,1,0,0,
        0,995,996,3,88,44,0,996,127,1,0,0,0,997,1001,5,104,0,0,998,1001,3,172,
        86,0,999,1001,5,100,0,0,1000,997,1,0,0,0,1000,998,1,0,0,0,1000,999,1,0,
        0,0,1001,129,1,0,0,0,1002,1003,5,52,0,0,1003,1008,3,136,68,0,1004,1005,
        5,56,0,0,1005,1007,3,136,68,0,1006,1004,1,0,0,0,1007,1010,1,0,0,0,1008,
        1006,1,0,0,0,1008,1009,1,0,0,0,1009,1011,1,0,0,0,1010,1008,1,0,0,0,1011,
        1012,5,53,0,0,1012,131,1,0,0,0,1013,1022,5,54,0,0,1014,1019,3,134,67,0,
        1015,1016,5,56,0,0,1016,1018,3,134,67,0,1017,1015,1,0,0,0,1018,1021,1,
        0,0,0,1019,1017,1,0,0,0,1019,1020,1,0,0,0,1020,1023,1,0,0,0,1021,1019,
        1,0,0,0,1022,1014,1,0,0,0,1022,1023,1,0,0,0,1023,1024,1,0,0,0,1024,1025,
        5,55,0,0,1025,133,1,0,0,0,1026,1027,5,50,0,0,1027,1028,3,136,68,0,1028,
        1029,5,51,0,0,1029,1032,1,0,0,0,1030,1032,3,136,68,0,1031,1026,1,0,0,0,
        1031,1030,1,0,0,0,1032,135,1,0,0,0,1033,1034,3,138,69,0,1034,137,1,0,0,
        0,1035,1040,3,140,70,0,1036,1037,5,80,0,0,1037,1039,3,140,70,0,1038,1036,
        1,0,0,0,1039,1042,1,0,0,0,1040,1038,1,0,0,0,1040,1041,1,0,0,0,1041,139,
        1,0,0,0,1042,1040,1,0,0,0,1043,1048,3,142,71,0,1044,1045,5,81,0,0,1045,
        1047,3,142,71,0,1046,1044,1,0,0,0,1047,1050,1,0,0,0,1048,1046,1,0,0,0,
        1048,1049,1,0,0,0,1049,141,1,0,0,0,1050,1048,1,0,0,0,1051,1056,3,144,72,
        0,1052,1053,5,79,0,0,1053,1055,3,144,72,0,1054,1052,1,0,0,0,1055,1058,
        1,0,0,0,1056,1054,1,0,0,0,1056,1057,1,0,0,0,1057,143,1,0,0,0,1058,1056,
        1,0,0,0,1059,1064,3,146,73,0,1060,1061,5,96,0,0,1061,1063,3,146,73,0,1062,
        1060,1,0,0,0,1063,1066,1,0,0,0,1064,1062,1,0,0,0,1064,1065,1,0,0,0,1065,
        145,1,0,0,0,1066,1064,1,0,0,0,1067,1072,3,148,74,0,1068,1069,5,97,0,0,
        1069,1071,3,148,74,0,1070,1068,1,0,0,0,1071,1074,1,0,0,0,1072,1070,1,0,
        0,0,1072,1073,1,0,0,0,1073,147,1,0,0,0,1074,1072,1,0,0,0,1075,1080,3,150,
        75,0,1076,1077,5,95,0,0,1077,1079,3,150,75,0,1078,1076,1,0,0,0,1079,1082,
        1,0,0,0,1080,1078,1,0,0,0,1080,1081,1,0,0,0,1081,149,1,0,0,0,1082,1080,
        1,0,0,0,1083,1088,3,152,76,0,1084,1085,7,10,0,0,1085,1087,3,152,76,0,1086,
        1084,1,0,0,0,1087,1090,1,0,0,0,1088,1086,1,0,0,0,1088,1089,1,0,0,0,1089,
        151,1,0,0,0,1090,1088,1,0,0,0,1091,1096,3,154,77,0,1092,1093,7,11,0,0,
        1093,1095,3,154,77,0,1094,1092,1,0,0,0,1095,1098,1,0,0,0,1096,1094,1,0,
        0,0,1096,1097,1,0,0,0,1097,153,1,0,0,0,1098,1096,1,0,0,0,1099,1104,3,156,
        78,0,1100,1101,7,12,0,0,1101,1103,3,156,78,0,1102,1100,1,0,0,0,1103,1106,
        1,0,0,0,1104,1102,1,0,0,0,1104,1105,1,0,0,0,1105,155,1,0,0,0,1106,1104,
        1,0,0,0,1107,1112,3,158,79,0,1108,1109,7,3,0,0,1109,1111,3,158,79,0,1110,
        1108,1,0,0,0,1111,1114,1,0,0,0,1112,1110,1,0,0,0,1112,1113,1,0,0,0,1113,
        157,1,0,0,0,1114,1112,1,0,0,0,1115,1120,3,160,80,0,1116,1117,7,13,0,0,
        1117,1119,3,160,80,0,1118,1116,1,0,0,0,1119,1122,1,0,0,0,1120,1118,1,0,
        0,0,1120,1121,1,0,0,0,1121,159,1,0,0,0,1122,1120,1,0,0,0,1123,1126,3,162,
        81,0,1124,1125,5,93,0,0,1125,1127,3,160,80,0,1126,1124,1,0,0,0,1126,1127,
        1,0,0,0,1127,161,1,0,0,0,1128,1129,7,14,0,0,1129,1132,3,162,81,0,1130,
        1132,3,164,82,0,1131,1128,1,0,0,0,1131,1130,1,0,0,0,1132,163,1,0,0,0,1133,
        1155,3,168,84,0,1134,1136,3,170,85,0,1135,1137,3,130,65,0,1136,1135,1,
        0,0,0,1136,1137,1,0,0,0,1137,1155,1,0,0,0,1138,1139,3,166,83,0,1139,1140,
        3,116,58,0,1140,1155,1,0,0,0,1141,1155,3,132,66,0,1142,1143,5,98,0,0,1143,
        1146,3,136,68,0,1144,1145,5,56,0,0,1145,1147,3,136,68,0,1146,1144,1,0,
        0,0,1146,1147,1,0,0,0,1147,1148,1,0,0,0,1148,1149,5,99,0,0,1149,1155,1,
        0,0,0,1150,1151,5,50,0,0,1151,1152,3,136,68,0,1152,1153,5,51,0,0,1153,
        1155,1,0,0,0,1154,1133,1,0,0,0,1154,1134,1,0,0,0,1154,1138,1,0,0,0,1154,
        1141,1,0,0,0,1154,1142,1,0,0,0,1154,1150,1,0,0,0,1155,165,1,0,0,0,1156,
        1161,3,172,86,0,1157,1161,5,85,0,0,1158,1161,5,86,0,0,1159,1161,5,87,0,
        0,1160,1156,1,0,0,0,1160,1157,1,0,0,0,1160,1158,1,0,0,0,1160,1159,1,0,
        0,0,1161,167,1,0,0,0,1162,1163,7,15,0,0,1163,169,1,0,0,0,1164,1165,3,172,
        86,0,1165,171,1,0,0,0,1166,1167,7,16,0,0,1167,173,1,0,0,0,1168,1170,5,
        113,0,0,1169,1168,1,0,0,0,1170,1171,1,0,0,0,1171,1169,1,0,0,0,1171,1172,
        1,0,0,0,1172,1175,1,0,0,0,1173,1175,5,57,0,0,1174,1169,1,0,0,0,1174,1173,
        1,0,0,0,1175,175,1,0,0,0,136,179,186,190,194,219,229,242,249,256,260,267,
        275,286,292,297,303,307,312,322,328,342,348,356,362,370,374,381,387,395,
        401,408,413,420,424,430,437,441,446,454,461,466,473,479,484,487,500,504,
        509,517,524,529,536,542,547,552,559,565,571,585,630,643,656,659,663,667,
        675,682,688,694,702,707,712,720,725,733,738,749,759,765,771,775,779,794,
        807,818,822,830,840,846,852,858,861,871,876,882,886,891,898,904,908,913,
        919,925,929,935,945,951,959,966,974,983,992,1000,1008,1019,1022,1031,1040,
        1048,1056,1064,1072,1080,1088,1096,1104,1112,1120,1126,1131,1136,1146,
        1154,1160,1171,1174
    ]

    internal
    static let _ATN = try! ATNDeserializer().deserialize(_serializedATN)
}