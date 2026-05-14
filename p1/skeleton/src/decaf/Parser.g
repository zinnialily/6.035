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

// ── Top-level ──────────────────────────────────────────────────────────────

// A program is: class Program { field_decl* method_decl* }
program : TK_class ID LCURLY field_decl* method_decl* RCURLY EOF ;

// ── Declarations ───────────────────────────────────────────────────────────

// Field declarations: one or more variables (scalar or fixed-size array), same type
field_decl : type var_list SEMI ;

var_list : var (COMMA var)* ;

// A single field variable: plain id or id[int_literal]
var : ID (LBRACK INTLITERAL RBRACK)? ;

// Method declaration: (type | void) name ( params? ) block
method_decl
  : (type | TK_void) ID LPAREN (type ID (COMMA type ID)*)? RPAREN block ;

// Block: { var_decl* statement* }
block : LCURLY var_decl* statement* RCURLY ;

// Types
type : TK_int | TK_boolean ;

// Local variable declarations: one or more ids, same type, per line
var_decl : type ID (COMMA ID)* SEMI ;

// ── Statements ─────────────────────────────────────────────────────────────

// Syntactic predicates on the first two tokens resolve the location/method_call
// ambiguity: both can start with an ID, but only method_call follows with '('.
statement
  : (ID LPAREN)    => method_call SEMI
  | (TK_callout)   => method_call SEMI
  | location assign_op expr SEMI
  | TK_if LPAREN expr RPAREN block
    (options {greedy=true;} : TK_else block)?
  | TK_for ID ASSIGN expr COMMA expr block
  | TK_return (options {greedy=true;} : expr)? SEMI
  | TK_break SEMI
  | TK_continue SEMI
  | block
  ;

// ── Locations and assignments ───────────────────────────────────────────────

location : ID (LBRACK expr RBRACK)? ;

assign_op : ASSIGN | PLUS_ASSIGN | MINUS_ASSIGN ;

// ── Method calls ───────────────────────────────────────────────────────────

method_call
  : ID LPAREN (expr (COMMA expr)*)? RPAREN
  | TK_callout LPAREN STRINGLITERAL (COMMA callout_arg)* RPAREN
  ;

// A callout argument is either a general expression or a bare string literal
// (string literals are not valid expressions in Decaf, so no ambiguity)
callout_arg : expr | STRINGLITERAL ;

// ── Expressions with proper operator precedence ────────────────────────────
// The original grammar listed 'expr bin_op expr' which is both left-recursive
// and ambiguous for an LL parser.  The rules below encode the precedence table
// from the Decaf spec (lowest to highest: ||, &&, ==!=, < > <= >=, +-, */%, unary).

expr          : cond_or_expr ;
cond_or_expr  : cond_and_expr (OR  cond_and_expr)* ;
cond_and_expr : eq_expr       (AND eq_expr)* ;
eq_expr       : rel_expr      ((EQ | NEQ)        rel_expr)* ;
rel_expr      : add_expr      ((LT | GT | LE | GE) add_expr)* ;
add_expr      : mul_expr      ((PLUS | MINUS)    mul_expr)* ;
mul_expr      : unary_expr    ((MULT | DIV | MOD) unary_expr)* ;

unary_expr
  : MINUS unary_expr
  | NOT   unary_expr
  | primary_expr
  ;

// primary_expr uses syntactic predicates to prefer method_call over location
// when the next two tokens are 'ID (' or 'callout'.
primary_expr
  : (ID LPAREN)  => method_call
  | (TK_callout) => method_call
  | location
  | literal
  | LPAREN expr RPAREN
  ;

// ── Literals ───────────────────────────────────────────────────────────────

literal
  : INTLITERAL
  | TK_true
  | TK_false
  | CHARLITERAL
  ;
