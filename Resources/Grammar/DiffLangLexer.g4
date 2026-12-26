lexer grammar DiffLangLexer;

import DiffLangIdentifiers;

options { caseInsensitive = true; }

MANIFOLD: 'manifold';
MAP: 'map';
ARROW: '->' | '→';
CHART: 'chart';
OPEN: 'open';
WHERE: 'where';
TRANSITION: 'transition';
INVERSE: 'inverse';
COORDINATES: 'coordinates';
IN: 'in';
INFINITY: 'infinity' | '∞';
DIMENSION: 'dimension';
POINT: 'point';
ON: 'on';
METRIC: 'metric';
VECTOR: 'vector';
COVECTOR: 'covector';
TENSOR: 'tensor';
TYPE: 'type';
AT: 'at';
SCALAR: 'scalar';
FIELD: 'field';
LET: 'let';
VAR: 'var';

PROGRAM: 'program';
SUB: 'sub';
FUNCTION: 'function';
END: 'end';
IF: 'if';
THEN: 'then';
ELSE: 'else';
FOR: 'for';
TO: 'to';
STEP: 'step';
NEXT: 'next';
WHILE: 'while';
DO: 'do';
UNTIL: 'until';
GOTO: 'goto';
GOSUB: 'gosub';
RETURN: 'return';
PRINT: 'print';
INPUT: 'input';
READ: 'read';
DATA: 'data';
TAB: 'tab';
DIV: 'div';
TRUE: 'true';
FALSE: 'false';

LPAREN: '(';
RPAREN: ')';
LBRACK: '[';
RBRACK: ']';
LBRACE: '{';
RBRACE: '}';
COMMA: ',';
COLON: ':';
SEMI: ';';
DOT: '.';

PLUS_ASSIGN: '+=';
MINUS_ASSIGN: '-=';
MUL_ASSIGN: '*=';
BIT_AND_ASSIGN: '&=';
BIT_OR_ASSIGN: '|=';
BIT_XOR_ASSIGN: '^=';
LSHIFT_ASSIGN: '<<=';
RSHIFT_ASSIGN: '>>=';
ASSIGN: '=';

EQEQ: '==';
NEQ: '!=' | '≠';
LE: '<=' | '≤';
GE: '>=' | '≥';
LT: '<';
GT: '>';
SPACESHIP: '<=>';
MEMBER_OF: '∈';
LSHIFT: '<<';
RSHIFT: '>>';
ANDAND: '&&';
OROR: '||';
XORXOR: '^^';
INC: '++';
DEC: '--';
TENSOR_PRODUCT: '⊗';
NABLA: '∇';
FLAT: '♭';
SHARP: '♯';
PLUS: '+';
MINUS: '-';
STAR: '*';
SLASH: '/';
MOD: '%';
POW: '^';
BANG: '!';
BIT_AND: '&';
BIT_OR: '|';
BIT_XOR: 'xor';
BAR_HASH: '|#';
HASH_BAR: '#|';

STRING: '"' (ESCAPE | ~["\\\r\n])* '"';
UNCLOSED_STRING: '"' (ESCAPE | ~["\\\r\n])*;
fragment ESCAPE: '\\' .;
HEX_NUMBER: '0x' [0-9a-f]+;
FLOAT_NUMBER
  : [0-9]+ '.' [0-9]* EXPONENT?
  | '.' [0-9]+ EXPONENT?
  | [0-9]+ EXPONENT
  ;
fragment EXPONENT: [e] [+-]? [0-9]+;
INTEGER: [0-9]+;

// Longest-match makes X♭ and α♯ identifiers, while standalone glyphs
// remain callable operators.
STRING_IDENTIFIER: ('_' | ID_START) ('_' | ID_CONTINUE | '♭' | '♯')* '$';
IDENTIFIER: ('_' | ID_START) ('_' | ID_CONTINUE | '♭' | '♯')*;

// Inserted only into an in-memory editor query. It is never valid source.
CURSOR: '\u{E000}';

CONTINUATION: '\\' [ \t\f]* EOL -> channel(HIDDEN);
LINE_COMMENT: '//' ~[\r\n]* -> channel(HIDDEN);
BLOCK_COMMENT: '/*' .*? '*/' -> channel(HIDDEN);
UNCLOSED_BLOCK_COMMENT: '/*' .*? EOF -> channel(HIDDEN);
WHITESPACE: [ \t\f]+ -> channel(HIDDEN);
EOL: '\r'? '\n';
ERROR_CHARACTER: .;
