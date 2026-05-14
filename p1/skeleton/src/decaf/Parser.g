header {package decaf;}

options
{
  mangleLiteralPrefix = "TK_";
  language="Java";
}

class DecafParser extends Parser;
options
{
  importVocab=DecafScanner;
  k=3;
  buildAST=true;
}

program: TK_class ID LCURLY field_decl* method_decl* RCURLY EOF; //a program is the keyword class, a name, {, 0(+) fields, 0(+) methods, }
//the program above specifies that all fields must come before methods 

field_decl: 
  type var_list SEMI//implements hfield decli → htypei � hidi | hidi ′ [′ hint literali ′ ]′ �+, ;
//obviously u can write it exactly like the code says but irl you'd want to split them for easier debugging

var_list: //a var list is one or more variables
  var (COMMA var)* ;

var:
  ID (LBRACK INT RBRACK)?; //could be b or b[10]

method_decl:
  (type|TK_void) ID LPAREN  (type ID (COMMA type ID)*)? RPAREN block;

block:
  LCURLY var_decl* statement* RCURLY;

statement
  : location assign_op expr SEMI
  | method_call SEMI
  | TK_if LPAREN expr RPAREN block TK_else block
  | TK_for ID ASSIGN expr COMMA expr block
  | TK_return expr SEMI
  | TK_break SEMI
  | TK_continue SEMI
  | block
  ;

//{ int x; }
var_decl:
  type ID (COMMA ID)* SEMI
  ;

//could either be x or x[expr]
location:
  ID (LBRACK expr RBRACK)?
  ;

//assignment operators
assign_op:
  ASSIGN
  | PLUS_ASSIGN
  | MINUS_ASSIGN
  ;

//method invocations
method_call:
  ID LPAREN (expr (COMMA expr)*)? RPAREN
  | TK_callout LPAREN STRING (COMMA callout_arg)* RPAREN
  ;

//either be expressions or string literals
callout_arg:
  expr
  | STRING
  ;

//expressions
expr
  : location
  | method_call
  | literal
  | expr bin_op expr
  | MINUS expr
  | NOT expr
  | LPAREN expr RPAREN
  ;

//literal values
literal
  : INT
  | CHAR
  | TK_true
  | TK_false
  ;

//binary operators
bin_op
  : PLUS
  | MINUS
  | MULT
  | DIV
  | MOD
  | LT
  | GT
  | LE
  | GE
  | EQ
  | NEQ
  | AND
  | OR
  ;

type
  : TK_int
  | TK_boolean
  ;
