parser grammar DiffLangParser;

options { tokenVocab = DiffLangLexer; }

// Canonical geometry program. Legacy syntax remains behind its own entry rules.
geometryProgram: geometrySeparator* (geometryStatement geometrySeparator+)*
    geometryStatement? EOF;
geometrySeparator: EOL | SEMI;
geometryStatement
  : MANIFOLD identifier DIMENSION INTEGER
  | chartDeclaration
  | openSubset
  | chartTransition
  | geometryMap
  | (LET | VAR) identifier ASSIGN cleanExpression
  | identifier ASSIGN cleanExpression
  | cleanExpression
  ;
// The condition is written in the chart's coordinates.
openSubset: OPEN identifier ON identifier WHERE EOL* cleanExpression;
chartTransition
  : TRANSITION identifier ARROW identifier ASSIGN EOL* cleanExpression
    (EOL* INVERSE EOL* cleanExpression)?
  ;
geometryMap
  : MAP identifier geometryParameterList+
    ARROW identifier ASSIGN EOL* cleanExpression
  // On a chart, the parameters are its coordinates. Without a target: Real.
  | MAP identifier ON identifier (ARROW identifier)? ASSIGN EOL* cleanExpression
  ;
// Several lists declare a family: ellipse(a, b) is itself a map of t.
geometryParameterList: LPAREN EOL* geometryParameters? EOL* RPAREN;
geometryParameters: geometryParameter (COMMA EOL* geometryParameter)*;
geometryParameter: identifier COLON identifier;

cleanExpression: cleanOr;
cleanOr: cleanAnd (OROR EOL* cleanAnd)*;
cleanAnd: cleanComparison (ANDAND EOL* cleanComparison)*;
cleanComparison: cleanAdditive ((EQEQ | NEQ | LT | LE | GT | GE) EOL* cleanAdditive)?;
cleanAdditive: cleanMultiplicative ((PLUS | MINUS) EOL* cleanMultiplicative)*;
cleanMultiplicative: cleanUnary ((STAR | SLASH) EOL* cleanUnary)*;
cleanUnary: (PLUS | MINUS | BANG) EOL* cleanUnary | cleanPower;
cleanPower: cleanPostfix (POW EOL* cleanUnary)?;
cleanPostfix: cleanPrimary cleanSuffix*;
cleanSuffix
  : LPAREN EOL* cleanArguments? EOL* RPAREN
  | LBRACK EOL* cleanExpression EOL* RBRACK
  ;
cleanArguments: cleanArgument (COMMA EOL* cleanArgument)*;
cleanArgument: ((identifier | STEP) ASSIGN)? cleanExpression;
cleanPrimary
  : INTEGER | FLOAT_NUMBER | TRUE | FALSE
  | cleanName
  | LBRACK EOL* cleanElements? EOL* RBRACK
  | LPAREN EOL* cleanExpression EOL* RPAREN
  ;
cleanElements: cleanExpression (COMMA EOL* cleanExpression)*;
cleanName: identifier | COORDINATES;

// Geometry and the inherited executable language share lexical and expression
// syntax, but deliberately remain separate semantic entry rules.
geometricDocument
  : statementSeparator* geometricLine
    (statementSeparator+ geometricLine)* statementSeparator* EOF
  ;

geometricLine
  : geometricDeclaration
  | LET identifier ASSIGN expression
  | COLON TYPE expression
  ;

geometricDeclaration
  : MANIFOLD identifier DIMENSION dimension
  | chartDeclaration
  | POINT identifier (ON | MEMBER_OF) identifier
  | METRIC identifier ON identifier
  | VECTOR identifier AT identifier
  | COVECTOR identifier AT identifier
  | TENSOR identifier TYPE LPAREN INTEGER COMMA INTEGER RPAREN AT identifier
  | SCALAR FIELD identifier ON identifier
  ;

chartDeclaration
  : CHART identifier ON identifier COORDINATES LPAREN
    chartCoordinate (COMMA chartCoordinate)* RPAREN
  ;
chartCoordinate: identifier (IN LPAREN coordinateBound COMMA coordinateBound RPAREN)?;
// A finite bound is a constant expression, such as 2*π.
coordinateBound: (PLUS | MINUS)? INFINITY | cleanAdditive;

dimension: INTEGER | identifier;
expressionUnit: expression EOF;

compilationUnit
  : statementSeparator* moduleDefinition
    (statementSeparator+ moduleDefinition)* statementSeparator* EOF
  ;

moduleDefinition
  : programDefinition
  | subroutineDefinition
  | functionDefinition
  ;

programDefinition: PROGRAM identifier parameters? statementSeparator* moduleBody;
subroutineDefinition: SUB identifier parameters? statementSeparator* moduleBody;
functionDefinition: FUNCTION identifier parameters? statementSeparator* moduleBody;
parameters: LPAREN parameter (COMMA parameter)* RPAREN;
parameter: variableReference;
moduleBody: (statementSeparator* statement)* statementSeparator* moduleEnd?;
moduleEnd: END (PROGRAM | SUB | FUNCTION)?;

statement
  : bindingDeclaration
  | assignmentStatement
  | printStatement
  | ifStatement
  | forStatement
  | whileStatement
  | gotoStatement
  | gosubStatement
  | returnStatement
  | callStatement
  | inputStatement
  | readStatement
  | dataStatement
  ;

bindingDeclaration: (LET | VAR) identifier ASSIGN expression;
assignmentStatement: lvalue assignmentOperator expression;
lvalue: variableReference arrayIndices?;
assignmentOperator
  : ASSIGN | PLUS_ASSIGN | MINUS_ASSIGN | MUL_ASSIGN
  | BIT_AND_ASSIGN | BIT_OR_ASSIGN | BIT_XOR_ASSIGN
  | LSHIFT_ASSIGN | RSHIFT_ASSIGN
  ;
printStatement: PRINT printItem (printSeparator printItem)* printSeparator?;
printItem: expression | TAB LPAREN expression RPAREN;
printSeparator: COMMA | SEMI;
ifStatement: IF expression THEN inlineOrBlockStatement (ELSE inlineOrBlockStatement)?;
inlineOrBlockStatement
  : statement
  | statementSeparator+ statement (statementSeparator+ statement)*
  ;
forStatement
  : FOR variableReference ASSIGN expression TO expression (STEP expression)?
    statementSeparator+ (statement statementSeparator+)* NEXT variableReference?
  ;
whileStatement
  : WHILE expression statementSeparator+
    (statement statementSeparator+)* (UNTIL expression)?
  | DO statementSeparator+ (statement statementSeparator+)* UNTIL expression
  ;
gotoStatement: GOTO targetLabel;
gosubStatement: GOSUB targetLabel;
returnStatement: RETURN expression?;
callStatement: moduleCall;
moduleCall: identifier argumentList?;
argumentList: LPAREN argument (COMMA argument)* RPAREN;
argument: expression | valueArray;
inputStatement: INPUT ioTarget (COMMA ioTarget)*;
readStatement: READ ioTarget (COMMA ioTarget)*;
dataStatement: DATA expression (COMMA expression)*;
ioTarget: lvalue;
targetLabel: INTEGER | identifier | STRING;
arrayIndices: LBRACK expression (COMMA expression)* RBRACK;
valueArray: LBRACE (valueArrayExpression (COMMA valueArrayExpression)*)? RBRACE;
valueArrayExpression: LPAREN expression RPAREN | expression;

expression: logicalOrExpression;
logicalOrExpression: logicalXorExpression (OROR logicalXorExpression)*;
logicalXorExpression: logicalAndExpression (XORXOR logicalAndExpression)*;
logicalAndExpression: bitwiseOrExpression (ANDAND bitwiseOrExpression)*;
bitwiseOrExpression: bitwiseXorExpression (BIT_OR bitwiseXorExpression)*;
bitwiseXorExpression: bitwiseAndExpression (BIT_XOR bitwiseAndExpression)*;
bitwiseAndExpression: equalityExpression (BIT_AND equalityExpression)*;
equalityExpression: relationalExpression ((EQEQ | NEQ) relationalExpression)*;
relationalExpression: shiftExpression ((LT | LE | GT | GE | SPACESHIP) shiftExpression)*;
shiftExpression: additiveExpression ((LSHIFT | RSHIFT) additiveExpression)*;
additiveExpression: multiplicativeExpression ((PLUS | MINUS) multiplicativeExpression)*;
multiplicativeExpression
  : powerExpression ((STAR | DIV | MOD | SLASH | TENSOR_PRODUCT) powerExpression)*
  ;
powerExpression: unaryExpression (POW powerExpression)?;
unaryExpression: (PLUS | MINUS | BANG | INC | DEC) unaryExpression | primaryExpression;
primaryExpression
  : literal
  | variableReference arrayIndices?
  | callableName argumentList
  | valueArray
  | BAR_HASH expression (COMMA expression)? HASH_BAR
  | LPAREN expression RPAREN
  ;
callableName: identifier | NABLA | FLAT | SHARP;
literal: INTEGER | FLOAT_NUMBER | HEX_NUMBER | STRING | TRUE | FALSE;
variableReference: identifier;
// These four words are keywords only where a declaration expects them.
identifier: IDENTIFIER | STRING_IDENTIFIER | OPEN | WHERE | TRANSITION | INVERSE;
statementSeparator: EOL+ | COLON;
