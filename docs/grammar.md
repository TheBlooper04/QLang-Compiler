<div align="center">

<h1>Q-Lang Grammar</h1>

**[English](#english)** &nbsp;·&nbsp; **[Español](#español)**

</div>

---

<a id="grammar"></a>

## Complete grammar · Gramática completa

```text
program               -> top_level_list

top_level_list        -> top_level_list top_level_item
                       | lambda

top_level_item        -> var_statement
                       | grouped_declaration
                       | label
                       | subprogram

var_statement         -> var_form SEMICOLON

var_form              -> var_declaration
                       | var_definition
                       | multi_var_declaration

var_declaration       -> ID COLON scope_qualifier type_qualifier var_type
var_definition        -> var_declaration ASSIGN_OP expr
multi_var_declaration -> ID COMMA id_list COLON scope_qualifier type_qualifier var_type

id_list               -> id_list COMMA ID
                       | ID

scope_qualifier       -> KW_GLOBAL | KW_INHERITED | lambda
type_qualifier        -> KW_CONST | lambda

var_type              -> basic_data_type
                       | var_type KW_TUPLE
                       | var_type KW_TABLE table_dimension
                       | var_type type_qualifier KW_POINTER

basic_data_type       -> KW_INT | KW_LONG | KW_CHAR | KW_BOOL | KW_FLOAT
                       | KW_DOUBLE | KW_STR

table_dimension       -> LBRACKET expr RBRACKET
                       | lambda

plain_type            -> basic_data_type
                       | var_type type_qualifier KW_POINTER

grouped_declaration   -> KW_DECLARE qualifiers SEMICOLON
qualifiers            -> only_scope | multiple_qualifiers
only_scope            -> scope_type LPAREN scope_var_list RPAREN
scope_type            -> KW_GLOBAL | KW_INHERITED

scope_var_list        -> scope_var_list scope_var_item
                       | scope_var_item

scope_var_item        -> ID COLON var_type ASSIGN_OP expr SEMICOLON
multiple_qualifiers   -> scope_qualifier type_qualifier var_type LPAREN multipleq_var_list RPAREN

multipleq_var_list    -> multipleq_var_list multipleq_var_item
                       | multipleq_var_item

multipleq_var_item    -> ID ASSIGN_OP expr SEMICOLON

label                 -> KW_DEFINE KW_LABEL id_list SEMICOLON

put_label             -> KW_DEFINE KW_LABEL ID COLON
                       | ID COLON

subprogram            -> function | procedure

function              -> KW_DEFINE KW_FUNCTION ID LPAREN params RPAREN COLON var_type
                             body
                         KW_END KW_FUNCTION SEMICOLON

procedure             -> KW_DEFINE KW_PROCEDURE ID LPAREN params RPAREN COLON
                             body
                         KW_END KW_PROCEDURE SEMICOLON

params                -> param_list | lambda

param_list            -> param_list COMMA param_item
                       | param_item

param_item            -> ID COLON type_qualifier var_type

body                  -> statements
                       | KW_PASS SEMICOLON

statements            -> statements stmt_item
                       | stmt_item

stmt_item             -> simple_stmt SEMICOLON
                       | var_statement
                       | grouped_declaration
                       | put_label
                       | conditional
                       | loop

simple_stmt           -> assignment
                       | incr_decr
                       | call
                       | deallocate
                       | break
                       | return
                       | jump

deallocate            -> KW_DEALLOCATE expr
break                 -> KW_BREAK
return                -> KW_RETURN return_value
return_value          -> KW_EARLY | expr
jump                  -> KW_GOTO ID

conditional           -> KW_IF expr KW_THEN
                             body
                         chained_structures
                         else_block
                         KW_END KW_IF SEMICOLON

chained_structures    -> chained_structures cond_struct
                       | lambda

cond_struct           -> KW_ELSEIF expr KW_THEN
                             body

else_block            -> KW_ELSE body
                       | lambda

loop                  -> while_loop | for_loop

while_loop            -> KW_WHILE expr KW_LOOP
                             body
                         KW_END KW_LOOP SEMICOLON

for_loop              -> KW_FOR ID KW_IN var_type
                             KW_RANGE LBRACKET expr DOTDOT expr end_range KW_LOOP
                             body
                         KW_END KW_LOOP SEMICOLON

end_range             -> RBRACKET | RPAREN

expr                  -> basic_expr
                       | bin_expr
                       | pre_expr
                       | post_expr
                       | assignment
                       | conversion
                       | ternary
                       | call
                       | memory_alloc
                       | tuple_lit
                       | table_lit
                       | incr_decr
                       | logical_neg

basic_expr            -> literal | constant_literals | var | parenthesis
literal               -> INT_LIT | REAL_LIT | STR_LIT | CHAR_LIT
constant_literals     -> KW_TRUE | KW_FALSE | KW_NULL
var                   -> ID
parenthesis           -> LPAREN expr RPAREN

bin_expr              -> expr PLUS_OP expr
                       | expr MINUS_OP expr
                       | expr MULT_OP expr
                       | expr DIV_OP expr
                       | expr INT_DIV_OP expr
                       | expr KW_MOD expr
                       | expr EQ_OP expr
                       | expr NE_OP expr
                       | expr LT_OP expr
                       | expr LE_OP expr
                       | expr GT_OP expr
                       | expr GE_OP expr
                       | expr KW_AND expr
                       | expr KW_OR expr
                       | expr KW_XOR expr

pre_expr              -> pre_op_types expr
pre_op_types          -> sign | pointer_ops
sign                  -> MINUS_OP | PLUS_OP
logical_neg           -> KW_NOT expr
pointer_ops           -> DEREF_OP | ADDRESS_OP

incr_decr             -> operand expr
                       | expr operand

operand               -> INC_OP | DECR_OP
post_expr             -> expr LBRACKET expr RBRACKET
conversion            -> expr KW_AS plain_type
ternary               -> expr QMARK expr COLON expr

assignment            -> expr assign_op_type expr
assign_op_type        -> basic | compound
basic                 -> ASSIGN_OP

compound              -> ADD_ASSIGN_OP | SUB_ASSIGN_OP | MULT_ASSIGN_OP
                       | DIV_ASSIGN_OP | INT_DIV_ASSIGN_OP | MOD_ASSIGN_OP

call                  -> KW_CALL ID with_args

with_args             -> KW_WITH KW_ARGS LPAREN args RPAREN
                       | lambda

args                  -> args COMMA expr
                       | expr

memory_alloc          -> KW_ALLOCATE plain_type num_elements

num_elements          -> LBRACKET expr RBRACKET
                       | lambda

tuple_lit             -> LPAREN tuple_elements RPAREN

tuple_elements        -> lambda
                       | expr COMMA
                       | expr COMMA item_list

table_lit             -> LBRACKET item_list RBRACKET

item_list             -> item_list COMMA expr
                       | expr
```

---

<a id="english"></a>

This document defines the context-free grammar of Q-Lang: which sequences of tokens form a valid program. The meaning of each construct is described in the [language specification](../README.md#english).

The [complete grammar](#grammar) is at the beginning of the document. The following sections explain it part by part.

## Contents

- [Complete grammar](#grammar)
- [1. Notation](#1-notation)
- [2. Program](#2-program)
- [3. Variable declarations](#3-variable-declarations)
- [4. Types](#4-types)
- [5. Grouped declarations](#5-grouped-declarations)
- [6. Labels](#6-labels)
- [7. Subprograms](#7-subprograms)
- [8. Bodies and statements](#8-bodies-and-statements)
- [9. Conditionals](#9-conditionals)
- [10. Loops](#10-loops)
- [11. Expressions](#11-expressions)
   - [11.1. Basic expressions](#111-basic-expressions)
   - [11.2. Operators](#112-operators)
   - [11.3. Assignment](#113-assignment)
   - [11.4. Calls and memory](#114-calls-and-memory)
   - [11.5. Tuple and table literals](#115-tuple-and-table-literals)
- [12. Precedence and associativity](#12-precedence-and-associativity)
- [13. Checks left to the semantic analysis](#13-checks-left-to-the-semantic-analysis)
- [Appendix: Tokens](#appendix-tokens)

---

## 1. Notation

| Element | Meaning |
| :--- | :--- |
| `UPPERCASE` | Terminal: a token returned by the scanner |
| `lowercase` | Non-terminal: defined by its own rule |
| `->` | Separates a non-terminal from its definition |
| `\|` | Separates alternatives |
| `lambda` | Empty alternative |

The start symbol is `program`. Tokens starting with `KW_` are keywords; their spelling and that of the remaining tokens are listed in the [appendix](#appendix-tokens).

Lists are **left-recursive**: the list comes before its new element (`item_list COMMA expr`). Bison then adds each element as soon as it is read, so the list keeps the order of the source code.

This document matches the rules in `src/parser/parser.y`, which writes `lambda` as `%empty`.

## 2. Program

A program is a list, possibly empty, of top-level elements in any order. The presence of the `main` function is checked by the semantic analysis.

```text
program        -> top_level_list

top_level_list -> top_level_list top_level_item
                | lambda

top_level_item -> var_statement | grouped_declaration | label | subprogram
```

## 3. Variable declarations

Only a declaration of a single name can include an initial value. The same rules are used inside and outside subprograms.

```text
var_statement         -> var_form SEMICOLON

var_form              -> var_declaration
                       | var_definition
                       | multi_var_declaration

var_declaration       -> ID COLON scope_qualifier type_qualifier var_type
var_definition        -> var_declaration ASSIGN_OP expr
multi_var_declaration -> ID COMMA id_list COLON scope_qualifier type_qualifier var_type

id_list               -> id_list COMMA ID
                       | ID

scope_qualifier       -> KW_GLOBAL | KW_INHERITED | lambda
type_qualifier        -> KW_CONST | lambda
```

Example:

```text
x : integer = 5;
a, b, c : long;
limit : global constant integer = 10;
```

## 4. Types

A type starts with exactly one basic type, followed by any number of suffixes. It is read from left to right: each suffix wraps everything before it. `plain_type` leaves out tables and tuples, which neither `as` nor `allocate` accept.

```text
var_type        -> basic_data_type
                 | var_type KW_TUPLE
                 | var_type KW_TABLE table_dimension
                 | var_type type_qualifier KW_POINTER

basic_data_type -> KW_INT | KW_LONG | KW_CHAR | KW_BOOL | KW_FLOAT | KW_DOUBLE
                 | KW_STR

table_dimension -> LBRACKET expr RBRACKET
                 | lambda

plain_type      -> basic_data_type
                 | var_type type_qualifier KW_POINTER
```

Example:

```text
v : integer table[10];
rows : integer table[3] tuple;
p : integer constant pointer;
```

## 5. Grouped declarations

The header decides the shape of the entries. If it includes a type, each entry gives a name and a value; if it only gives the scope, each entry also states its type.

```text
grouped_declaration -> KW_DECLARE qualifiers SEMICOLON
qualifiers          -> only_scope | multiple_qualifiers
only_scope          -> scope_type LPAREN scope_var_list RPAREN
scope_type          -> KW_GLOBAL | KW_INHERITED

scope_var_list      -> scope_var_list scope_var_item
                     | scope_var_item

scope_var_item      -> ID COLON var_type ASSIGN_OP expr SEMICOLON
multiple_qualifiers -> scope_qualifier type_qualifier var_type LPAREN multipleq_var_list RPAREN

multipleq_var_list  -> multipleq_var_list multipleq_var_item
                     | multipleq_var_item

multipleq_var_item  -> ID ASSIGN_OP expr SEMICOLON
```

Example:

```text
declare global ( a : integer = 1; b : long = 2; );
declare global constant integer ( c = 3; d = 4; );
```

## 6. Labels

`label` declares labels outside subprograms. `put_label` places one at a point of the code and is only used inside them.

```text
label     -> KW_DEFINE KW_LABEL id_list SEMICOLON

put_label -> KW_DEFINE KW_LABEL ID COLON
           | ID COLON
```

Example:

```text
define label start, finish;
```

## 7. Subprograms

The header of a procedure ends with a colon; that of a function ends with its return type.

```text
subprogram -> function | procedure

function   -> KW_DEFINE KW_FUNCTION ID LPAREN params RPAREN COLON var_type
                  body
              KW_END KW_FUNCTION SEMICOLON

procedure  -> KW_DEFINE KW_PROCEDURE ID LPAREN params RPAREN COLON
                  body
              KW_END KW_PROCEDURE SEMICOLON

params     -> param_list | lambda

param_list -> param_list COMMA param_item
            | param_item

param_item -> ID COLON type_qualifier var_type
```

Example:

```text
define function add(a : constant integer, b : integer) : integer
    return a + b;
end function;
```

## 8. Bodies and statements

A body is either a single `pass;` or one or more statements, so an empty body is a syntax error. The only expressions accepted as statements are assignments, `++` / `--` and calls.

```text
body         -> statements
              | KW_PASS SEMICOLON

statements   -> statements stmt_item
              | stmt_item

stmt_item    -> simple_stmt SEMICOLON
              | var_statement
              | grouped_declaration
              | put_label
              | conditional
              | loop

simple_stmt  -> assignment
              | incr_decr
              | call
              | deallocate
              | break
              | return
              | jump

deallocate   -> KW_DEALLOCATE expr
break        -> KW_BREAK
return       -> KW_RETURN return_value
return_value -> KW_EARLY | expr
jump         -> KW_GOTO ID
```

## 9. Conditionals

`elseif` continues the same conditional. An `if` inside an `else` block is a new one, with its own `end if;`.

```text
conditional        -> KW_IF expr KW_THEN
                          body
                      chained_structures
                      else_block
                      KW_END KW_IF SEMICOLON

chained_structures -> chained_structures cond_struct
                    | lambda

cond_struct        -> KW_ELSEIF expr KW_THEN
                          body

else_block         -> KW_ELSE body
                    | lambda
```

Example:

```text
if x > 0 then
    y = 1;
elseif x == 0 then
    pass;
else
    y = 2;
end if;
```

## 10. Loops

The closing delimiter of the range decides whether the upper bound is excluded, `)`, or included, `]`.

```text
loop       -> while_loop | for_loop

while_loop -> KW_WHILE expr KW_LOOP
                  body
              KW_END KW_LOOP SEMICOLON

for_loop   -> KW_FOR ID KW_IN var_type
                  KW_RANGE LBRACKET expr DOTDOT expr end_range KW_LOOP
                  body
              KW_END KW_LOOP SEMICOLON

end_range  -> RBRACKET | RPAREN
```

Example:

```text
for i in integer range[0 .. 10) loop
    total += i;
end loop;
```

## 11. Expressions

Every alternative groups one kind of expression, detailed in the following subsections.

```text
expr -> basic_expr
      | bin_expr
      | pre_expr
      | post_expr
      | assignment
      | conversion
      | ternary
      | call
      | memory_alloc
      | tuple_lit
      | table_lit
      | incr_decr
      | logical_neg
```

### 11.1. Basic expressions

```text
basic_expr        -> literal | constant_literals | var | parenthesis
literal           -> INT_LIT | REAL_LIT | STR_LIT | CHAR_LIT
constant_literals -> KW_TRUE | KW_FALSE | KW_NULL
var               -> ID
parenthesis       -> LPAREN expr RPAREN
```

### 11.2. Operators

`not` has its own rule because its precedence is much lower than that of the other prefix operators: `not a == b` is `not (a == b)`, whereas `-a == b` is `(-a) == b`.

```text
bin_expr     -> expr PLUS_OP expr
              | expr MINUS_OP expr
              | expr MULT_OP expr
              | expr DIV_OP expr
              | expr INT_DIV_OP expr
              | expr KW_MOD expr
              | expr EQ_OP expr
              | expr NE_OP expr
              | expr LT_OP expr
              | expr LE_OP expr
              | expr GT_OP expr
              | expr GE_OP expr
              | expr KW_AND expr
              | expr KW_OR expr
              | expr KW_XOR expr

pre_expr     -> pre_op_types expr
pre_op_types -> sign | pointer_ops
sign         -> MINUS_OP | PLUS_OP
logical_neg  -> KW_NOT expr
pointer_ops  -> DEREF_OP | ADDRESS_OP

incr_decr    -> operand expr
              | expr operand

operand      -> INC_OP | DECR_OP
post_expr    -> expr LBRACKET expr RBRACKET
conversion   -> expr KW_AS plain_type
ternary      -> expr QMARK expr COLON expr
```

Example:

```text
y = a + b * c;
y = ~ptr++;
y = a > b ? a : b;
z = x as float;
```

### 11.3. Assignment

The left-hand side is any expression, so that `v[0] = 5;` and `~p = 5;` are accepted. The semantic analysis checks that it can be assigned.

```text
assignment     -> expr assign_op_type expr
assign_op_type -> basic | compound
basic          -> ASSIGN_OP

compound       -> ADD_ASSIGN_OP | SUB_ASSIGN_OP | MULT_ASSIGN_OP
                | DIV_ASSIGN_OP | INT_DIV_ASSIGN_OP | MOD_ASSIGN_OP
```

### 11.4. Calls and memory

`call` is the same rule as an expression and as a statement.

```text
call         -> KW_CALL ID with_args

with_args    -> KW_WITH KW_ARGS LPAREN args RPAREN
              | lambda

args         -> args COMMA expr
              | expr

memory_alloc -> KW_ALLOCATE plain_type num_elements

num_elements -> LBRACKET expr RBRACKET
              | lambda
```

Example:

```text
y = 1 + call add with args(2, 3);
p = allocate integer[n];
```

### 11.5. Tuple and table literals

A single-element tuple needs a trailing comma, which tells `(5,)` apart from `(5)`.

```text
tuple_lit      -> LPAREN tuple_elements RPAREN

tuple_elements -> lambda
                | expr COMMA
                | expr COMMA item_list

table_lit      -> LBRACKET item_list RBRACKET

item_list      -> item_list COMMA expr
                | expr
```

Example:

```text
t = (5,);
v = [1, 2, 3];
```

## 12. Precedence and associativity

The rules of `bin_expr` do not say how `a + b * c` is grouped: on their own they are **ambiguous on purpose**. The following table removes the ambiguity, from the lowest precedence to the highest. The reasons behind this order are in [Section 6.5 of the README](../README.md#65-precedence-and-associativity).

| | Operators | Category | Associativity |
| :---: | :--- | :--- | :--- |
| 1 | `=` `+=` `-=` `*=` `/=` `//=` `mod=` | Assignment | Right to left |
| 2 | `? :` | Ternary | Right to left |
| 3 | `or` | Logical | Left to right |
| 4 | `xor` | Logical | Left to right |
| 5 | `and` | Logical | Left to right |
| 6 | `not` | Logical negation | Prefix |
| 7 | `==` `!=` | Equality | Left to right |
| 8 | `<` `<=` `>` `>=` | Relational | Left to right |
| 9 | `+` `-` | Additive | Left to right |
| 10 | `*` `/` `//` `mod` | Multiplicative | Left to right |
| 11 | `as` | Conversion | Left to right |
| 12 | `+` `-` `~` `@` `++` `--` `allocate` | Prefix | Prefix |
| 13 | `[]` `++` `--` | Postfix | Left to right |

Parentheses always come first. In `table[n]` and `allocate T[n]`, a `[` right after the type is always the size.

## 13. Checks left to the semantic analysis

The grammar accepts some programs that Q-Lang forbids, because rejecting them requires knowing names, types or context:

- `main` exists, is a function and returns `integer`.
- `global` is only used outside subprograms, and `inherited` only inside them.
- The left-hand side of an assignment, the operand of `++` / `--` and that of `deallocate` can be modified.
- `break` is inside a loop.
- `return` with a value is in a function, and `return early;` in a procedure.
- A call used as a statement refers to a procedure.
- A table declared without a size has an initial value.

## Appendix: Tokens

**Keywords**

| Token | Text | Token | Text |
| :--- | :--- | :--- | :--- |
| `KW_DEFINE` | `define` | `KW_PASS` | `pass` |
| `KW_DECLARE` | `declare` | `KW_END` | `end` |
| `KW_FUNCTION` | `function` | `KW_AND` | `and` |
| `KW_PROCEDURE` | `procedure` | `KW_OR` | `or` |
| `KW_LABEL` | `label` | `KW_NOT` | `not` |
| `KW_CONST` | `constant` | `KW_XOR` | `xor` |
| `KW_GLOBAL` | `global` | `KW_MOD` | `mod` |
| `KW_INHERITED` | `inherited` | `KW_AS` | `as` |
| `KW_CALL` | `call` | `KW_ALLOCATE` | `allocate` |
| `KW_WITH` | `with` | `KW_DEALLOCATE` | `deallocate` |
| `KW_ARGS` | `args` | `KW_TRUE` | `True` |
| `KW_RETURN` | `return` | `KW_FALSE` | `False` |
| `KW_EARLY` | `early` | `KW_NULL` | `null` |
| `KW_IF` | `if` | `KW_CHAR` | `character` |
| `KW_THEN` | `then` | `KW_INT` | `integer` |
| `KW_ELSE` | `else` | `KW_LONG` | `long` |
| `KW_ELSEIF` | `elseif` | `KW_FLOAT` | `float` |
| `KW_WHILE` | `while` | `KW_DOUBLE` | `double` |
| `KW_FOR` | `for` | `KW_BOOL` | `boolean` |
| `KW_IN` | `in` | `KW_STR` | `string` |
| `KW_RANGE` | `range` | `KW_TUPLE` | `tuple` |
| `KW_LOOP` | `loop` | `KW_TABLE` | `table` |
| `KW_BREAK` | `break` | `KW_POINTER` | `pointer` |
| `KW_GOTO` | `goto` | | |

**Operators and punctuation**

| Token | Text | Token | Text |
| :--- | :--- | :--- | :--- |
| `PLUS_OP` | `+` | `MULT_ASSIGN_OP` | `*=` |
| `MINUS_OP` | `-` | `DIV_ASSIGN_OP` | `/=` |
| `MULT_OP` | `*` | `INT_DIV_ASSIGN_OP` | `//=` |
| `DIV_OP` | `/` | `MOD_ASSIGN_OP` | `mod=` |
| `INT_DIV_OP` | `//` | `ADDRESS_OP` | `@` |
| `INC_OP` | `++` | `DEREF_OP` | `~` |
| `DECR_OP` | `--` | `QMARK` | `?` |
| `EQ_OP` | `==` | `LPAREN` | `(` |
| `NE_OP` | `!=` | `RPAREN` | `)` |
| `LT_OP` | `<` | `LBRACKET` | `[` |
| `LE_OP` | `<=` | `RBRACKET` | `]` |
| `GT_OP` | `>` | `SEMICOLON` | `;` |
| `GE_OP` | `>=` | `COLON` | `:` |
| `ASSIGN_OP` | `=` | `COMMA` | `,` |
| `ADD_ASSIGN_OP` | `+=` | `DOTDOT` | `..` |
| `SUB_ASSIGN_OP` | `-=` | | |

**Identifiers and literals**

| Token | Example |
| :--- | :--- |
| `ID` | `total` |
| `INT_LIT` | `42` · `%1010` · `#755` · `$FF` |
| `REAL_LIT` | `3.14` · `1.5E+05` |
| `STR_LIT` | `"text"` |
| `CHAR_LIT` | `'A'` · `'\n'` |

---

<a id="español"></a>

Este documento define la gramática libre de contexto de Q-Lang: qué secuencias de tokens forman un programa válido. El significado de cada construcción se describe en la [especificación del lenguaje](../README.md#español).

La [gramática completa](#grammar) está al principio del documento. Las secciones siguientes la explican por partes.

## Contenidos

- [Gramática completa](#grammar)
- [1. Notación](#1-notación)
- [2. Programa](#2-programa)
- [3. Declaración de variables](#3-declaración-de-variables)
- [4. Tipos](#4-tipos)
- [5. Declaraciones agrupadas](#5-declaraciones-agrupadas)
- [6. Etiquetas](#6-etiquetas)
- [7. Subprogramas](#7-subprogramas)
- [8. Cuerpos y sentencias](#8-cuerpos-y-sentencias)
- [9. Condicionales](#9-condicionales)
- [10. Bucles](#10-bucles)
- [11. Expresiones](#11-expresiones)
   - [11.1. Expresiones básicas](#111-expresiones-básicas)
   - [11.2. Operadores](#112-operadores)
   - [11.3. Asignación](#113-asignación)
   - [11.4. Llamadas y memoria](#114-llamadas-y-memoria)
   - [11.5. Literales de tupla y tabla](#115-literales-de-tupla-y-tabla)
- [12. Precedencia y asociatividad](#12-precedencia-y-asociatividad)
- [13. Comprobaciones que hace el análisis semántico](#13-comprobaciones-que-hace-el-análisis-semántico)
- [Apéndice: Tokens](#apéndice-tokens)

---

## 1. Notación

| Elemento | Significado |
| :--- | :--- |
| `MAYÚSCULAS` | Terminal: un token que devuelve el analizador léxico |
| `minúsculas` | No terminal: definido por su propia regla |
| `->` | Separa un no terminal de su definición |
| `\|` | Separa alternativas |
| `lambda` | Alternativa vacía |

El símbolo inicial es `program`. Los tokens que empiezan por `KW_` son palabras clave; su escritura y la de los demás tokens está en el [apéndice](#apéndice-tokens).

Las listas son **recursivas por la izquierda**: la lista va antes que su nuevo elemento (`item_list COMMA expr`). Así, Bison añade cada elemento en cuanto lo lee, y la lista conserva el orden del código fuente.

Este documento coincide con las reglas de `src/parser/parser.y`, donde `lambda` se escribe `%empty`.

## 2. Programa

Un programa es una lista, que puede estar vacía, de elementos de nivel superior en cualquier orden. El análisis semántico comprueba que exista la función `main`.

```text
program        -> top_level_list

top_level_list -> top_level_list top_level_item
                | lambda

top_level_item -> var_statement | grouped_declaration | label | subprogram
```

## 3. Declaración de variables

Solo la declaración de un único nombre puede incluir un valor inicial. Las mismas reglas se usan dentro y fuera de los subprogramas.

```text
var_statement         -> var_form SEMICOLON

var_form              -> var_declaration
                       | var_definition
                       | multi_var_declaration

var_declaration       -> ID COLON scope_qualifier type_qualifier var_type
var_definition        -> var_declaration ASSIGN_OP expr
multi_var_declaration -> ID COMMA id_list COLON scope_qualifier type_qualifier var_type

id_list               -> id_list COMMA ID
                       | ID

scope_qualifier       -> KW_GLOBAL | KW_INHERITED | lambda
type_qualifier        -> KW_CONST | lambda
```

Ejemplo:

```text
x : integer = 5;
a, b, c : long;
limit : global constant integer = 10;
```

## 4. Tipos

Un tipo empieza por un único tipo básico, seguido de cualquier número de sufijos. Se lee de izquierda a derecha: cada sufijo envuelve todo lo anterior. `plain_type` deja fuera las tablas y las tuplas, que ni `as` ni `allocate` admiten.

```text
var_type        -> basic_data_type
                 | var_type KW_TUPLE
                 | var_type KW_TABLE table_dimension
                 | var_type type_qualifier KW_POINTER

basic_data_type -> KW_INT | KW_LONG | KW_CHAR | KW_BOOL | KW_FLOAT | KW_DOUBLE
                 | KW_STR

table_dimension -> LBRACKET expr RBRACKET
                 | lambda

plain_type      -> basic_data_type
                 | var_type type_qualifier KW_POINTER
```

Ejemplo:

```text
v : integer table[10];
rows : integer table[3] tuple;
p : integer constant pointer;
```

## 5. Declaraciones agrupadas

La cabecera decide la forma de las entradas. Si incluye un tipo, cada entrada da un nombre y un valor; si solo indica el ámbito, cada entrada añade también su tipo.

```text
grouped_declaration -> KW_DECLARE qualifiers SEMICOLON
qualifiers          -> only_scope | multiple_qualifiers
only_scope          -> scope_type LPAREN scope_var_list RPAREN
scope_type          -> KW_GLOBAL | KW_INHERITED

scope_var_list      -> scope_var_list scope_var_item
                     | scope_var_item

scope_var_item      -> ID COLON var_type ASSIGN_OP expr SEMICOLON
multiple_qualifiers -> scope_qualifier type_qualifier var_type LPAREN multipleq_var_list RPAREN

multipleq_var_list  -> multipleq_var_list multipleq_var_item
                     | multipleq_var_item

multipleq_var_item  -> ID ASSIGN_OP expr SEMICOLON
```

Ejemplo:

```text
declare global ( a : integer = 1; b : long = 2; );
declare global constant integer ( c = 3; d = 4; );
```

## 6. Etiquetas

`label` declara etiquetas fuera de los subprogramas. `put_label` coloca una en un punto del código y solo se usa dentro de ellos.

```text
label     -> KW_DEFINE KW_LABEL id_list SEMICOLON

put_label -> KW_DEFINE KW_LABEL ID COLON
           | ID COLON
```

Ejemplo:

```text
define label start, finish;
```

## 7. Subprogramas

La cabecera de un procedimiento termina en dos puntos; la de una función, en su tipo de retorno.

```text
subprogram -> function | procedure

function   -> KW_DEFINE KW_FUNCTION ID LPAREN params RPAREN COLON var_type
                  body
              KW_END KW_FUNCTION SEMICOLON

procedure  -> KW_DEFINE KW_PROCEDURE ID LPAREN params RPAREN COLON
                  body
              KW_END KW_PROCEDURE SEMICOLON

params     -> param_list | lambda

param_list -> param_list COMMA param_item
            | param_item

param_item -> ID COLON type_qualifier var_type
```

Ejemplo:

```text
define function add(a : constant integer, b : integer) : integer
    return a + b;
end function;
```

## 8. Cuerpos y sentencias

Un cuerpo es un único `pass;` o una o más sentencias, así que un cuerpo vacío es un error de sintaxis. Las únicas expresiones admitidas como sentencia son las asignaciones, `++` / `--` y las llamadas.

```text
body         -> statements
              | KW_PASS SEMICOLON

statements   -> statements stmt_item
              | stmt_item

stmt_item    -> simple_stmt SEMICOLON
              | var_statement
              | grouped_declaration
              | put_label
              | conditional
              | loop

simple_stmt  -> assignment
              | incr_decr
              | call
              | deallocate
              | break
              | return
              | jump

deallocate   -> KW_DEALLOCATE expr
break        -> KW_BREAK
return       -> KW_RETURN return_value
return_value -> KW_EARLY | expr
jump         -> KW_GOTO ID
```

## 9. Condicionales

`elseif` continúa el mismo condicional. Un `if` dentro de un bloque `else` es uno nuevo, con su propio `end if;`.

```text
conditional        -> KW_IF expr KW_THEN
                          body
                      chained_structures
                      else_block
                      KW_END KW_IF SEMICOLON

chained_structures -> chained_structures cond_struct
                    | lambda

cond_struct        -> KW_ELSEIF expr KW_THEN
                          body

else_block         -> KW_ELSE body
                    | lambda
```

Ejemplo:

```text
if x > 0 then
    y = 1;
elseif x == 0 then
    pass;
else
    y = 2;
end if;
```

## 10. Bucles

El delimitador de cierre del rango decide si el límite superior queda excluido, `)`, o incluido, `]`.

```text
loop       -> while_loop | for_loop

while_loop -> KW_WHILE expr KW_LOOP
                  body
              KW_END KW_LOOP SEMICOLON

for_loop   -> KW_FOR ID KW_IN var_type
                  KW_RANGE LBRACKET expr DOTDOT expr end_range KW_LOOP
                  body
              KW_END KW_LOOP SEMICOLON

end_range  -> RBRACKET | RPAREN
```

Ejemplo:

```text
for i in integer range[0 .. 10) loop
    total += i;
end loop;
```

## 11. Expresiones

Cada alternativa agrupa una clase de expresión, detallada en los apartados siguientes.

```text
expr -> basic_expr
      | bin_expr
      | pre_expr
      | post_expr
      | assignment
      | conversion
      | ternary
      | call
      | memory_alloc
      | tuple_lit
      | table_lit
      | incr_decr
      | logical_neg
```

### 11.1. Expresiones básicas

```text
basic_expr        -> literal | constant_literals | var | parenthesis
literal           -> INT_LIT | REAL_LIT | STR_LIT | CHAR_LIT
constant_literals -> KW_TRUE | KW_FALSE | KW_NULL
var               -> ID
parenthesis       -> LPAREN expr RPAREN
```

### 11.2. Operadores

`not` tiene su propia regla porque su precedencia es mucho menor que la de los demás operadores prefijos: `not a == b` es `not (a == b)`, mientras que `-a == b` es `(-a) == b`.

```text
bin_expr     -> expr PLUS_OP expr
              | expr MINUS_OP expr
              | expr MULT_OP expr
              | expr DIV_OP expr
              | expr INT_DIV_OP expr
              | expr KW_MOD expr
              | expr EQ_OP expr
              | expr NE_OP expr
              | expr LT_OP expr
              | expr LE_OP expr
              | expr GT_OP expr
              | expr GE_OP expr
              | expr KW_AND expr
              | expr KW_OR expr
              | expr KW_XOR expr

pre_expr     -> pre_op_types expr
pre_op_types -> sign | pointer_ops
sign         -> MINUS_OP | PLUS_OP
logical_neg  -> KW_NOT expr
pointer_ops  -> DEREF_OP | ADDRESS_OP

incr_decr    -> operand expr
              | expr operand

operand      -> INC_OP | DECR_OP
post_expr    -> expr LBRACKET expr RBRACKET
conversion   -> expr KW_AS plain_type
ternary      -> expr QMARK expr COLON expr
```

Ejemplo:

```text
y = a + b * c;
y = ~ptr++;
y = a > b ? a : b;
z = x as float;
```

### 11.3. Asignación

La parte izquierda es cualquier expresión, para admitir `v[0] = 5;` y `~p = 5;`. El análisis semántico comprueba que se le pueda asignar un valor.

```text
assignment     -> expr assign_op_type expr
assign_op_type -> basic | compound
basic          -> ASSIGN_OP

compound       -> ADD_ASSIGN_OP | SUB_ASSIGN_OP | MULT_ASSIGN_OP
                | DIV_ASSIGN_OP | INT_DIV_ASSIGN_OP | MOD_ASSIGN_OP
```

### 11.4. Llamadas y memoria

`call` es la misma regla como expresión y como sentencia.

```text
call         -> KW_CALL ID with_args

with_args    -> KW_WITH KW_ARGS LPAREN args RPAREN
              | lambda

args         -> args COMMA expr
              | expr

memory_alloc -> KW_ALLOCATE plain_type num_elements

num_elements -> LBRACKET expr RBRACKET
              | lambda
```

Ejemplo:

```text
y = 1 + call add with args(2, 3);
p = allocate integer[n];
```

### 11.5. Literales de tupla y tabla

Una tupla de un elemento necesita una coma final, que distingue `(5,)` de `(5)`.

```text
tuple_lit      -> LPAREN tuple_elements RPAREN

tuple_elements -> lambda
                | expr COMMA
                | expr COMMA item_list

table_lit      -> LBRACKET item_list RBRACKET

item_list      -> item_list COMMA expr
                | expr
```

Ejemplo:

```text
t = (5,);
v = [1, 2, 3];
```

## 12. Precedencia y asociatividad

Las reglas de `bin_expr` no indican cómo se agrupa `a + b * c`: por sí solas son **ambiguas a propósito**. La siguiente tabla elimina la ambigüedad, de menor a mayor precedencia. Las razones de este orden están en la [Sección 6.5 del README](../README.md#65-precedencia-y-asociatividad).

| | Operadores | Categoría | Asociatividad |
| :---: | :--- | :--- | :--- |
| 1 | `=` `+=` `-=` `*=` `/=` `//=` `mod=` | Asignación | Derecha a izquierda |
| 2 | `? :` | Ternario | Derecha a izquierda |
| 3 | `or` | Lógicos | Izquierda a derecha |
| 4 | `xor` | Lógicos | Izquierda a derecha |
| 5 | `and` | Lógicos | Izquierda a derecha |
| 6 | `not` | Negación lógica | Prefijo |
| 7 | `==` `!=` | Igualdad | Izquierda a derecha |
| 8 | `<` `<=` `>` `>=` | Relacionales | Izquierda a derecha |
| 9 | `+` `-` | Aditivos | Izquierda a derecha |
| 10 | `*` `/` `//` `mod` | Multiplicativos | Izquierda a derecha |
| 11 | `as` | Conversión | Izquierda a derecha |
| 12 | `+` `-` `~` `@` `++` `--` `allocate` | Prefijos | Prefijo |
| 13 | `[]` `++` `--` | Postfijos | Izquierda a derecha |

Los paréntesis van siempre primero. En `table[n]` y `allocate T[n]`, un `[` justo detrás del tipo es siempre el tamaño.

## 13. Comprobaciones que hace el análisis semántico

La gramática acepta algunos programas que Q-Lang prohíbe, porque para rechazarlos hace falta conocer nombres, tipos o contexto:

- `main` existe, es una función y devuelve `integer`.
- `global` solo se usa fuera de los subprogramas, e `inherited`, solo dentro.
- La parte izquierda de una asignación, el operando de `++` / `--` y el de `deallocate` se pueden modificar.
- `break` está dentro de un bucle.
- `return` con valor está en una función, y `return early;`, en un procedimiento.
- Una llamada usada como sentencia se refiere a un procedimiento.
- Una tabla declarada sin tamaño tiene un valor inicial.

## Apéndice: Tokens

**Palabras clave**

| Token | Texto | Token | Texto |
| :--- | :--- | :--- | :--- |
| `KW_DEFINE` | `define` | `KW_PASS` | `pass` |
| `KW_DECLARE` | `declare` | `KW_END` | `end` |
| `KW_FUNCTION` | `function` | `KW_AND` | `and` |
| `KW_PROCEDURE` | `procedure` | `KW_OR` | `or` |
| `KW_LABEL` | `label` | `KW_NOT` | `not` |
| `KW_CONST` | `constant` | `KW_XOR` | `xor` |
| `KW_GLOBAL` | `global` | `KW_MOD` | `mod` |
| `KW_INHERITED` | `inherited` | `KW_AS` | `as` |
| `KW_CALL` | `call` | `KW_ALLOCATE` | `allocate` |
| `KW_WITH` | `with` | `KW_DEALLOCATE` | `deallocate` |
| `KW_ARGS` | `args` | `KW_TRUE` | `True` |
| `KW_RETURN` | `return` | `KW_FALSE` | `False` |
| `KW_EARLY` | `early` | `KW_NULL` | `null` |
| `KW_IF` | `if` | `KW_CHAR` | `character` |
| `KW_THEN` | `then` | `KW_INT` | `integer` |
| `KW_ELSE` | `else` | `KW_LONG` | `long` |
| `KW_ELSEIF` | `elseif` | `KW_FLOAT` | `float` |
| `KW_WHILE` | `while` | `KW_DOUBLE` | `double` |
| `KW_FOR` | `for` | `KW_BOOL` | `boolean` |
| `KW_IN` | `in` | `KW_STR` | `string` |
| `KW_RANGE` | `range` | `KW_TUPLE` | `tuple` |
| `KW_LOOP` | `loop` | `KW_TABLE` | `table` |
| `KW_BREAK` | `break` | `KW_POINTER` | `pointer` |
| `KW_GOTO` | `goto` | | |

**Operadores y puntuación**

| Token | Texto | Token | Texto |
| :--- | :--- | :--- | :--- |
| `PLUS_OP` | `+` | `MULT_ASSIGN_OP` | `*=` |
| `MINUS_OP` | `-` | `DIV_ASSIGN_OP` | `/=` |
| `MULT_OP` | `*` | `INT_DIV_ASSIGN_OP` | `//=` |
| `DIV_OP` | `/` | `MOD_ASSIGN_OP` | `mod=` |
| `INT_DIV_OP` | `//` | `ADDRESS_OP` | `@` |
| `INC_OP` | `++` | `DEREF_OP` | `~` |
| `DECR_OP` | `--` | `QMARK` | `?` |
| `EQ_OP` | `==` | `LPAREN` | `(` |
| `NE_OP` | `!=` | `RPAREN` | `)` |
| `LT_OP` | `<` | `LBRACKET` | `[` |
| `LE_OP` | `<=` | `RBRACKET` | `]` |
| `GT_OP` | `>` | `SEMICOLON` | `;` |
| `GE_OP` | `>=` | `COLON` | `:` |
| `ASSIGN_OP` | `=` | `COMMA` | `,` |
| `ADD_ASSIGN_OP` | `+=` | `DOTDOT` | `..` |
| `SUB_ASSIGN_OP` | `-=` | | |

**Identificadores y literales**

| Token | Ejemplo |
| :--- | :--- |
| `ID` | `total` |
| `INT_LIT` | `42` · `%1010` · `#755` · `$FF` |
| `REAL_LIT` | `3.14` · `1.5E+05` |
| `STR_LIT` | `"text"` |
| `CHAR_LIT` | `'A'` · `'\n'` |