// goal: note illegal characters, missing quotation marks, and other lexical errors
header {package decaf;}

options 
{
  mangleLiteralPrefix = "TK_";
  language="Java";
}

class DecafScanner extends Lexer;

options 
{
  k=2;
}

tokens { //keywords
  "boolean";
  "break";
  "callout";
  "class";
  "continue";
  "else";
  "false";
  "for";
  "if";
  "int";
  "return";
  "true";
  "void";
}

//are from top to bottom so all the potential mishap things should be placed higher up
//delimeters
LPAREN options { paraphrase = "("; } : "(";
RPAREN options { paraphrase = ")"; } : ")";

LBRACK options { paraphrase = "["; } : "[";
RBRACK options { paraphrase = "]"; } : "]";

LCURLY options { paraphrase = "{"; } : "{";
RCURLY options { paraphrase = "}"; } : "}";

SEMI options { paraphrase = ";"; } : ";";
COMMA options { paraphrase = ","; } : ",";

// arithmetic
PLUS  : "+" ;
MINUS : "-" ;
MULT  : "*" ;
DIV   : "/" ;
MOD   : "%" ;

// relational
EQ  : "==" ;
NEQ : "!=" ;
LT  : "<" ;
LE  : "<=" ;
GT  : ">" ;
GE  : ">=" ;

// logical
AND : "&&" ;
OR  : "||" ;
NOT : "!" ;

// assignment
ASSIGN : "=" ;

INT options {paraphrase = "an integer"; } :('0'..'9')+; 
ID options { paraphrase = "an identifier"; } : 
  ('a'..'z' | 'A'..'Z' | '_') //first character must be at least one of these;; while you can add the "+" after to signify it's one or more, identifier = letter_or_underscore + (letter_or_digit_or_underscore)* is prefered by defintiion
  ('a'..'z' | 'A'..'Z' | '_' | '0'..'9')* //after first character, u can have 0 or more of these characters "*"
  ;

INTLITERAL:
// whitespace should include tabs too
WS_ : (' ' | '\t' | '\n' {newline();}) {_ttype = Token.SKIP; };

//match start of comment - "//" and consume everything (*) until you hit a new line + then hit the new line character by '/n',, skip in parsing since it's a comment and newline to keep the line tracker right
SL_COMMENT 
: "//" (~'\n')* ('\n' {newline();} | EOF)
  {_ttype = Token.SKIP; newline (); }
;

CHAR : '\'' (ESC|~'\'') '\'';
STRING : '"' (ESC|~'"')* '"';

protected
ESC :  '\\' ('n'|'"'|'\\'|'\'');
