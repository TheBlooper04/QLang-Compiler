<div align="center">

<h1>Q-Lang</h1>

<p><strong>Quirky Language</strong><br>
An imperative, strongly typed programming language and its compiler, <code>qlangc</code>.</p>

**[English](#english)** &nbsp;·&nbsp; **[Español](#español)**

</div>

---

<a id="english"></a>

> **Q-Lang is a work in progress.** The lexical and syntactic analyzers are implemented; the remaining compiler phases and some parts of the specification are still pending. Items marked with 🚧 are intentionally left open and will be defined in future revisions.

## Contents

1. [Overview and Compiler Architecture](#1-overview-and-compiler-architecture)
2. [Language Overview](#2-language-overview)
3. [Lexical Conventions](#3-lexical-conventions)
   - [3.1. Identifiers](#31-identifiers)
   - [3.2. Naming Style](#32-naming-style)
   - [3.3. Keywords](#33-keywords)
   - [3.4. Statements and Blocks](#34-statements-and-blocks)
   - [3.5. Comments and Whitespace](#35-comments-and-whitespace)
   - [3.6. Lexical Errors](#36-lexical-errors)
4. [Type System](#4-type-system)
   - [4.1. Basic Types](#41-basic-types)
   - [4.2. Strings](#42-strings)
   - [4.3. Tuples](#43-tuples)
   - [4.4. Tables](#44-tables)
   - [4.5. Indexing](#45-indexing)
   - [4.6. Pointers](#46-pointers)
   - [4.7. Type Conversions and Strict Typing](#47-type-conversions-and-strict-typing)
5. [Variables and Constants](#5-variables-and-constants)
   - [5.1. Declaration](#51-declaration)
   - [5.2. Definition](#52-definition)
   - [5.3. Assignment](#53-assignment)
   - [5.4. Constants](#54-constants)
6. [Operators](#6-operators)
   - [6.1. Basic Operators](#61-basic-operators)
   - [6.2. Increment and Decrement](#62-increment-and-decrement)
   - [6.3. Ternary Operator](#63-ternary-operator)
   - [6.4. Compound Assignment](#64-compound-assignment)
   - [6.5. Precedence and Associativity](#65-precedence-and-associativity)
7. [Control Flow](#7-control-flow)
   - [7.1. Conditionals](#71-conditionals)
   - [7.2. While Loop](#72-while-loop)
   - [7.3. For Loop](#73-for-loop)
   - [7.4. Loop Control and Early Exit](#74-loop-control-and-early-exit)
   - [7.5. Labels and Jumps](#75-labels-and-jumps)
   - [7.6. Empty Blocks](#76-empty-blocks)
8. [Subprograms](#8-subprograms)
   - [8.1. Subprogram Definitions](#81-subprogram-definitions)
   - [8.2. Subprogram Calls](#82-subprogram-calls)
   - [8.3. Entry Point](#83-entry-point)
9. [Visibility and Scope](#9-visibility-and-scope)
   - [9.1. Global Scope](#91-global-scope)
   - [9.2. Inherited Scope](#92-inherited-scope)
   - [9.3. Grouped Declarations](#93-grouped-declarations)
10. [Pointers](#10-pointers)
    - [10.1. Pointer Operators](#101-pointer-operators)
    - [10.2. Pointer Declaration and Definition](#102-pointer-declaration-and-definition)
    - [10.3. Null Pointer](#103-null-pointer)
    - [10.4. Pointer Arithmetic](#104-pointer-arithmetic)
    - [10.5. Dynamic Memory Management](#105-dynamic-memory-management)
11. [Roadmap](#11-roadmap)
12. [Appendix: Syntax Quick Reference](#appendix-syntax-quick-reference)

---

## 1. Overview and Compiler Architecture

**Q-Lang** (*Quirky Language*) is an imperative, strongly typed programming language designed and implemented as part of a **Compilers** course project. This repository contains two things: the **specification of the language** and the **implementation of its compiler**, `qlangc`.

> 🚧 **Section in development.** The project objectives and a detailed description of each compiler phase will be added here soon.

### Compilation pipeline

The compiler is organized in the classic sequence of phases. Each phase consumes the output of the previous one and reports its own class of errors.

```mermaid
flowchart LR
    A["Q-Lang<br/>source code"] --> B["Lexical<br/>analysis"]
    B -->|tokens| C["Syntactic<br/>analysis"]
    C -->|AST| D["Semantic<br/>analysis"]
    D -->|validated program| E["Code<br/>generation"]
    E --> F["Target<br/>code"]
```

| Phase | Responsibility | Typical errors reported | Status |
| :--- | :--- | :--- | :---: |
| **Lexical analysis** | Splits the source text into tokens (identifiers, keywords, literals, operators). | Malformed numbers, unclosed literals, unknown symbols | Implemented |
| **Syntactic analysis** | Checks that the token sequence follows the grammar of the language and builds the abstract syntax tree (AST). | Missing `;`, unclosed blocks | Implemented |
| **Semantic analysis** | Checks meaning: declared names, type compatibility, constant and return rules. | Type mismatch, assignment to a `constant` | 🚧 Pending |
| **Code generation** | Produces the target code for the validated program. | — | 🚧 Pending |

### Building the compiler

`qlangc` is written in C++17 with **Flex** (scanner) and **Bison** 3.0 or later (parser), and it is built with **GNU Make** 4.3 or later. From the root of the repository:

```bash
make          # builds build/qlangc
make clean    # deletes the build/ directory
```

Only the files affected by a change are compiled again. Bison always runs before the scanner and `main.cpp` are compiled, because it generates `parser.hpp`, which both include. The `build/` directory only holds generated files, so it can be deleted at any time.

### Usage

```bash
build/qlangc program.ql             # checks the program
build/qlangc program.ql --tokens    # also prints its tokens
build/qlangc program.ql --ast       # also prints its syntax tree
```

The file must have the `.ql` extension and goes before the flags. Both flags can be used together and in any order. Without them, a correct program prints nothing.

`--tokens` prints each token with its line, its name and its text, and `--ast` prints the syntax tree, which shows how each expression is grouped. For this program:

```text
total : global integer = 1 + 2 * 3;
```

`--tokens` prints:

```text
1     ID                   total
1     COLON                :
1     KW_GLOBAL            global
1     KW_INT               integer
1     ASSIGN_OP            =
1     INT_LIT              1
1     PLUS_OP              +
1     INT_LIT              2
1     MULT_OP              *
1     INT_LIT              3
1     SEMICOLON            ;
```

And `--ast` prints this tree, where the product is a child of the sum:

```text
Program
  VarDeclaration total global
    BasicType integer
    Binary +
      Literal integer 1
      Binary *
        Literal integer 2
        Literal integer 3
```

Error messages go to the standard error output with their line number, followed by a count of the lexical and syntax errors found. After a syntax error, the parser skips to the next `;` and continues, so a single run can report several. One mistake may also cause further errors in the lines that follow, so it is best to fix the first one first. The syntax tree is only printed when there are no errors.

The exit code tells what happened:

| Exit code | Meaning |
| :---: | :--- |
| `0` | The program is lexically and syntactically correct. |
| `1` | Syntax errors. |
| `2` | The parser ran out of memory. |
| `3` | The file name is missing. |
| `4` | The file cannot be opened. |
| `5` | Lexical errors. This code takes priority over syntax errors in the same file. |
| `6` | Unknown flag. |
| `7` | The file does not have the `.ql` extension. |

### Project structure

| Path | Contents |
| :--- | :--- |
| `src/lexer/lexer.l` | Scanner: patterns, keywords and lexical errors. |
| `src/parser/parser.y` | Parser: grammar, precedence table and the actions that build the AST. |
| `src/ast/` | AST nodes (`ast.hpp`) and how they are printed (`ast.cpp`). |
| `src/main.cpp` | Entry point: command-line options and exit codes. |
| `docs/grammar.md` | Complete grammar of the language. |
| `tests/` | Q-Lang programs used to test the compiler. |
| `Makefile` | Build rules. |
| `build/` | Generated files and the `qlangc` executable. |

---

## 2. Language Overview

### Design principles

- **Imperative.** A program is a set of subprograms whose statements read and modify state.
- **Strongly typed.** Every variable, parameter and function result has a declared type, and implicit conversions between different types are forbidden.
- **Explicit by design.** Functions (which return a value) and procedures (which do not) are different constructs, every subprogram invocation uses the `call` keyword, type conversions require `as`, and a function's result can never be silently discarded.
- **Keyword-delimited blocks.** Blocks are opened and closed with words (`then`, `loop`, `end if;`, …) instead of braces or indentation.
- **Uniform declarations.** Every variable, whatever its type, is declared with the same shape: `name : [scope] [constant] type`.

### A first look

```text
define function sum_up_to(n : constant integer) : integer
    total : integer = 0;
    i : integer = 1;

    while i <= n loop
        total += i;
        i += 1;
    end loop;

    return total;
end function;

define function main() : integer
    limit : integer = 10;
    result : integer = call sum_up_to with args(limit);

    return (result == 55) ? 0 : 1;
end function;
```

This short program already uses the core of the language: typed definitions, a constant parameter, a `while` loop, compound assignment, a function call whose result is stored, the ternary operator, and the `main` entry point that returns an exit code.

---

## 3. Lexical Conventions

### 3.1. Identifiers

Identifiers name variables, constants, labels and subprograms. They follow these rules:

| Rule | Description |
| :--- | :--- |
| **Starting character** | Must be a letter (`a-z`, `A-Z`) or an underscore (`_`). |
| **Remaining characters** | Any number of letters, digits (`0-9`) or underscores. |
| **Restrictions** | Cannot start with a digit, contain spaces or special characters (`?`, `*`, …), or match a [keyword](#33-keywords). |
| **Case** | Uppercase and lowercase letters are different: `total` and `Total` are two distinct identifiers. |

**Valid identifiers:** `my_variable` · `_my_variable` · `_` · `______variable_with_underscores_` · `MyBeautifulVariable` · `iLoveProgrammingLanguages`

The following names are not valid. Only the first one is a **lexical error**: in the others, each piece is a valid token on its own, so it is the **syntactic analysis** that rejects them when they appear where a single name is expected.

| Invalid name | Reason | How the scanner reads it |
| :--- | :--- | :--- |
| `7MyNewVariable` | Starts with a digit | Lexical error |
| `IsThisAValidVariable?` | Contains `?` | An identifier and the symbol `?` |
| `Do*I*Even*Know` | Contains `*` | Four identifiers separated by `*` |
| `I think this is correct` | Contains spaces | Five identifiers |

### 3.2. Naming Style

Q-Lang adopts **`snake_case`** (lowercase words separated by underscores) as its standard naming convention, in the same spirit as Python.

```text
my_variable
some_random_variable
snake_case_convention
```

> `snake_case` is a **recommended style**, not a rule: it is meant to keep code readable and consistent, but the compiler does **not** enforce it. Names such as `MyBeautifulVariable` are lexically valid.

### 3.3. Keywords

These words are reserved and cannot be used as identifiers. They are case-sensitive: `True` is a keyword, whereas `true` is an ordinary identifier.

| Group | Keywords |
| :--- | :--- |
| **Declarations and scope** | `define` · `declare` · `function` · `procedure` · `label` · `constant` · `global` · `inherited` |
| **Subprogram calls** | `call` · `with` · `args` · `return` · `early` |
| **Control flow and jumps** | `if` · `then` · `else` · `elseif` · `while` · `for` · `in` · `range` · `loop` · `break` · `goto` · `pass` · `end` |
| **Logical, arithmetic and conversion operators** | `and` · `or` · `not` · `xor` · `mod` · `as` |
| **Dynamic memory management** | `allocate` · `deallocate` |
| **Literal values** | `True` · `False` · `null` |
| **Types** | `character` · `integer` · `long` · `float` · `double` · `boolean` · `string` · `tuple` · `table` · `pointer` |

The name `main` is not a keyword, but it is also special: it identifies the function that acts as the program's [entry point](#83-entry-point).

> This is the list recognized by the current scanner. It may grow as the pending parts of the language are defined.

### 3.4. Statements and Blocks

- Every **statement** ends with a semicolon (`;`).
- Every **block** is closed with the `end` keyword followed by the construct it closes, also terminated by `;`.
- An **expression** can only be used as a statement if it changes something: assignments, simple or compound, and `++` / `--`. A line such as `a + b;` computes a value and discards it, so it is a syntax error.

| Construct | Opening | Closing |
| :--- | :--- | :--- |
| Conditional | `if E then` | `end if;` |
| While / for loop | `while E loop` · `for … loop` | `end loop;` |
| Function | `define function … : return_type` | `end function;` |
| Procedure | `define procedure …:` | `end procedure;` |

### 3.5. Comments and Whitespace

A comment starts with **`>>`** and extends to the end of the line. It can take up a whole line or follow a statement. There are no block comments.

```text
>> A comment on its own line
total : integer = 20 // 4;     >> a comment after a statement
```

- **Not to be confused with `//`**, which is the [integer-division operator](#61-basic-operators).
- **Inside a string or character literal**, `>>` has no special meaning: `">> text"` is an ordinary string.
- **Whitespace** (spaces, tabs and line breaks) only separates tokens. The compiler ignores it, so indentation is free and serves readability alone.

### 3.6. Lexical Errors

The scanner reports each malformed element with its line number and **continues the analysis**, so a single run shows every lexical error it finds. A program with lexical errors is always rejected.

| Error | Examples |
| :--- | :--- |
| Decimal number with leading zeros | `007` |
| Identifier that starts with a digit | `7abc` |
| Digits that do not belong to the number's base | `%102` · `#789` · `$ff` |
| Malformed real number | `007.5` · `1.5E` |
| Invalid character literal | `''` · `'ab'` · `'\q'` |
| Invalid escape sequence in a string | `"\q"` |
| Character or string literal not closed on its line | `'a` · `"text` |
| Unknown symbol | `&` · `!` |

---

## 4. Type System

Q-Lang is **strongly typed**: every variable must be given a type when it is declared, and that type determines how its value is stored and which operations apply to it. Types are divided into **basic types** (a single value) and **compound types** (collections and references).

### 4.1. Basic Types

| Type | Size | Description | Value range |
| :--- | :---: | :--- | :--- |
| `character` | 1 byte | A single character. | One character |
| `integer` | 4 bytes | Signed integer, standard precision. | −2³¹ … 2³¹ − 1 |
| `long` | 8 bytes | Signed integer, extended precision. | −2⁶³ … 2⁶³ − 1 |
| `float` | 4 bytes | Floating-point number, single precision. | ≈ 7 significant digits |
| `double` | 8 bytes | Floating-point number, double precision. | ≈ 15 significant digits |
| `boolean` | 4 bytes | Logical value. | `True` / `False` |

> The ranges are the usual ones for signed two's-complement integers and IEEE 754 floating point of the stated sizes. They will be confirmed once code generation is implemented.

**Booleans.** A `boolean` accepts the literals `True` and `False`. Any **integer literal** also adapts to a `boolean`: `0` is `False` and any non-zero literal is `True`. Integer variables and expressions are **not** implicitly converted to `boolean` (see [Section 4.7](#47-type-conversions-and-strict-typing)).

```text
flag_a : boolean = True;
flag_b : boolean = 0;       >> False
flag_c : boolean = 1;       >> True
flag_d : boolean = 25;      >> True: any non-zero integer literal
flag_e : boolean = $0;      >> False: a hexadecimal literal that equals zero
```

**Integer literals.** Integer values can be written in four bases. Decimal numbers carry no prefix; the other bases use a one-character prefix followed by the digits of that base:

| Base | Prefix | Digits | Example | Decimal value |
| :--- | :---: | :--- | :--- | :---: |
| Decimal | none | `0`–`9` | `255` | 255 |
| Binary | `%` | `0`–`1` | `%11111111` | 255 |
| Octal | `#` | `0`–`7` | `#377` | 255 |
| Hexadecimal | `$` | `0`–`9`, `A`–`F` | `$FF` | 255 |

```text
mask : integer = %1010;        >> 10
perms : integer = #755;        >> 493
color : integer = $FF8800;     >> 16746496
```

- Decimal numbers **cannot have leading zeros**: `7` is valid and `007` is not. The other bases do allow them (`%0011`, `$0F`).
- Hexadecimal digits are written in **uppercase**: `$FF` is valid and `$ff` is not.
- The sign is not part of the literal: `-5` is the [unary minus](#61-basic-operators) applied to `5`.

**Real literals.** A real number needs a decimal point with **digits on both sides**, and can be followed by an exponent with an optional sign:

| Valid | Invalid | Reason |
| :--- | :--- | :--- |
| `3.14` · `0.5` | `.5` · `3.` | Digits missing on one side of the point |
| `1.5E10` · `2.0e-3` · `1.5E+05` | `1E5` | An exponent also requires the decimal point (`1.0E5`) |

**Character literals.** A character is written between single quotes (`'A'`) and contains exactly one ASCII character or one escape sequence.

**Escape sequences.** Character and string literals share the same ones. Any other combination is a lexical error.

| Sequence | Meaning | Sequence | Meaning |
| :---: | :--- | :---: | :--- |
| `\n` | Line feed | `\'` | Single quote |
| `\t` | Tab | `\"` | Double quote |
| `\r` | Carriage return | `\\` | Backslash |
| `\0` | Null character | | |

### 4.2. Strings

A `string` is a sequence of characters written between double quotes. It must be closed on the same line and accepts the [escape sequences](#41-basic-types) of character literals.

```text
greeting : string = "Some text";
quoted : string = "She said \"hello\"\n";
```

- **Default value.** A `string` declared without an initial value is automatically initialized to the empty string `""`.
- **Operations.** 🚧 *To be defined.*

### 4.3. Tuples

A `tuple` is an ordered, **immutable** collection of elements of the **same type**.

```text
variable_name : type tuple = (value1, value2, value3, ...);
```

- **Immutability.** The contents of a tuple cannot be modified at runtime. Its values and length are fixed and evaluated at compile time.
- **Homogeneity.** All the elements of a tuple share a single type, which can be basic or compound. This allows tuples and tables to be nested inside other tuples.
- **Single-element tuples.** They need a trailing comma: `(5,)` is a tuple, whereas `(5)` is the number 5 in parentheses.
- **Empty tuples.** An empty tuple is written `()`. A tuple declared without an initial value is assigned `()` by default.
- **Element access.** Elements are read through zero-based indexing (`t[i]`), described in [Section 4.5](#45-indexing).

### 4.4. Tables

A `table` is an ordered, **mutable** collection of fixed size: the Q-Lang equivalent of a fixed-length array.

```text
variable_name : type table[size];
variable_name : type table = [value1, value2, value3, ...];
```

- **Fixed size, mutable contents.** The length of a table is fixed when it is created, while its elements can be read and reassigned at runtime.
- **Dimensions.** They are written in square brackets after `table`. In a **declaration** without initial values they are mandatory. In a **definition** with explicit values, the compiler **infers** them automatically.
- **Element access.** Elements are read and modified through zero-based indexing (`v[i]` and `v[i] = value`), described in [Section 4.5](#45-indexing).

**Tuple vs. table at a glance**

| | `tuple` | `table` |
| :--- | :---: | :---: |
| Delimiters | `( )` | `[ ]` |
| Elements mutable at runtime | No | Yes |
| Length fixed on creation | Yes | Yes |
| Indexing `c[i]` | Read-only (R-value) | Read and write (R-value and L-value) |
| Default when uninitialized | `()` | Dimensions are mandatory |

**Nested types**

Types are read **from left to right**: each word wraps everything written before it.

```text
grades : integer table[10];                 >> a table of 10 integers
rows : integer table[3] tuple;              >> a tuple of tables of 3 integers
matrix : integer table[3] table[2];         >> a table of 2 tables of 3 integers
```

Indexing starts from the outermost container, which is the **last** one written. In `matrix[i][j]`, `i` goes from `0` to `1` and `j` from `0` to `2`.

### 4.5. Indexing

The elements of a `tuple` or a `table` are accessed with the postfix subscript operator **`[]`**, using **zero-based indexing**: valid positions go from `0` to `length - 1`, which matches the range `range[0 .. length)`.

```text
element = container[index];     >> read: valid for tuples and tables
table_var[index] = new_value;   >> write: valid only for tables that are not constant
```

**Rules**

1. **Index type.** The index must be an integer value (`integer`, `long` or an integer literal that adapts to one of them). Any other type, such as `float` or `boolean`, is a semantic error.
2. **Result type.** Indexing a `T tuple` or a `T table` produces a value of type `T`.
3. **Read and write access.** On a tuple, `t[i]` is read-only (an R-value), so `t[i] = x;` is a semantic error. On a table, `v[i]` can be read and assigned (an L-value), unless the table was declared `constant`.
4. **Nested containers** are indexed from left to right: `matrix[i][j]` is grouped as `(matrix[i])[j]`.
5. **Tuples and tables only.** Pointers do not support `[]`; they are traversed with pointer arithmetic (`~(ptr + i)`, see [Section 10.4](#104-pointer-arithmetic)).

**Bounds checking**

Every indexed access is checked for bounds, either at compile time or at runtime:

| Index | Checked | When it is out of range |
| :--- | :--- | :--- |
| A constant expression (`v[3]`, `v[-1]`) on a container whose length is known statically (always for tuples, and for tables whose size is fixed at declaration or definition) | By `qlangc`, during semantic analysis | Compile-time semantic error. A negative constant index is always an error. |
| A dynamic expression (`v[i]`) | By the generated code, before the element is read or written | Runtime error that aborts execution. |

> To make the runtime check possible inside subprograms, a `table` keeps its length alongside its data.

```text
coords : integer tuple = (10, 20, 30);
first : integer = coords[0];            >> valid: 10
coords[1] = 99;                         >> semantic error: tuples are immutable
bad_t : integer = coords[3];            >> semantic error: static index 3 out of bounds [0..2]

scores : integer table = [5, 8, 12];
scores[1] = 10;                         >> valid: scores is now [5, 10, 12]
scores[0] += scores[2];                 >> valid: scores[0] becomes 17

idx : integer = 4;
val : integer = scores[idx];            >> runtime error: dynamic index 4 out of bounds [0..2]
```

### 4.6. Pointers

A `pointer` is a variable whose value is a **memory address** pointing to a value of a given type:

```text
ptr : type pointer = @variable;
```

Pointer operators (`@` and `~`), the null pointer `null`, declaration and initialization, pointer arithmetic and heap allocation (`allocate` and `deallocate`) are described in [Section 10](#10-pointers).

### 4.7. Type Conversions and Strict Typing

Q-Lang follows a **strict type equivalence** model, inspired by Ada: there are **no implicit conversions** between values of different types, not even when no precision would be lost (`integer` to `long`, `float` to `double`).

| Context | Rule |
| :--- | :--- |
| **Binary operators** (`+` `-` `*` `/` `//` `mod` `==` `!=` `<` `<=` `>` `>=`) | Both operands must have exactly the same type. The only exception is pointer arithmetic (see [Section 10.4](#104-pointer-arithmetic)). |
| **Assignments, initializations and arguments** | The expression must have exactly the declared type of its target. |
| **Conditions** (`if`, `while`, ternary) | The condition must be of type `boolean`. |

**Universal literals.** To avoid casts on constant values, literals have no fixed type in advance: they adopt the type their context expects, as long as the value fits in that type.

- An **integer literal** (`42`, `%1010`, `#755`, `$FF`) can act as `character`, `integer`, `long` or `boolean` (`0` is `False`, anything else is `True`). In a pointer initialization it can also act as an explicit address (`$7FFF00`).
- A **real literal** (`3.14`) can act as `float` or `double`.
- `null` can act as a pointer of any type.

```text
a : integer = 10;
b : long = 20;              >> valid: the literal 20 adapts to 'long'
c : long = b + 5;           >> valid: the literal 5 adapts to 'long'

d : long = a + b;           >> semantic error: 'integer' and 'long' cannot be mixed
d : long = (a as long) + b; >> valid: explicit conversion

if a then                   >> semantic error: 'a' is 'integer', not 'boolean'
    pass;
end if;

if a != 0 then              >> valid: the comparison produces a 'boolean'
    pass;
end if;
```

**Explicit conversion with `as`.** To combine or assign values of different types, the programmer requests the conversion explicitly with the binary infix operator `as`:

```text
expression as target_type
```

| Conversion | Kind | Behavior |
| :--- | :--- | :--- |
| `integer` → `long` | Widening | Keeps the value, extending the sign from 32 to 64 bits. |
| `long` → `integer` | Narrowing | Binary truncation: discards the upper 32 bits and keeps the lower 32, so it may overflow. |
| `integer` / `long` → `float` / `double` | Real conversion | Gives the nearest IEEE 754 value; a large integer converted to `float` may lose low-order precision. |
| `float` / `double` → `integer` / `long` | Truncation | Truncates toward zero and discards the fractional part: `3.9 as integer` is `3`, and `-3.9 as integer` is `-3`. |
| `float` ↔ `double` | Precision | `float as double` widens without loss; `double as float` rounds to the nearest 32-bit value. |
| `character` ↔ `integer` / `long` | Character code | Converts between a 1-byte character and its numeric code (ASCII or byte value). |
| Numeric → `boolean` | Truthiness | Zero (`0` or `0.0`) gives `False`; any other value gives `True`. |
| `boolean` → `integer` / `long` | Numeric flag | `True` gives `1` and `False` gives `0`. |
| `T1 pointer` → `T2 pointer` | Reinterpretation | Keeps the address and changes the type used when dereferencing (`~`). |
| `T pointer` ↔ `integer` / `long` | Raw address | Gets the numeric address of a pointer, or builds a pointer from an integer address. |
| `string`, `tuple`, `table` ↔ any type | Not allowed | Semantic error: structured types cannot be converted with `as`. |

```text
price : double = 19.95;
whole_units : integer = price as integer;                >> 19 (truncated toward zero)

total : integer = 7;
count : integer = 2;
average : float = (total as float) / (count as float);   >> 3.5

letter : character = 'A';
ascii_code : integer = letter as integer;                >> 65

is_active : boolean = ascii_code as boolean;             >> True
numeric_flag : integer = is_active as integer;           >> 1

raw_ptr : integer pointer = $7FFF00;
byte_ptr : character pointer = raw_ptr as character pointer;   >> reinterpretation
```

---

## 5. Variables and Constants

Q-Lang distinguishes between **declaring** a variable (reserving its identifier and type) and **defining** it (declaring it and giving it an initial value in the same statement).

Every declaration or definition, **whatever its type**, follows one single canonical shape:

```text
variable_name : [scope] [constant] type;
variable_name : [scope] [constant] type = value;
```

> In syntax templates, square brackets mark **optional** parts and should not be typed, except for the `[ ]` delimiters of table literals, table dimensions, indexing, `range` and `allocate`. Both `[scope]` (`global` or `inherited`, see [Section 9](#9-visibility-and-scope)) and `[constant]` are optional, but whenever they appear they **must** follow this exact order before `type`. Pointers add one more optional `constant`, right before `pointer` (see [Section 10](#10-pointers)).

### 5.1. Declaration

```text
>> Single declaration
variable_name : [scope] [constant] type;

>> Multiple declaration of the same type
variable1, variable2, variable3 : [scope] [constant] type;
```

```text
x : integer;
y : long;
a, b, c : integer;      >> a, b and c are all integers
t, n : long;
```

### 5.2. Definition

A definition adds an initial value to the declaration:

```text
variable_name : [scope] [constant] type = value;
```

```text
x : integer = 4;
y : float = 4.5;
z : boolean = 0;        >> evaluates to False
w : boolean = True;     >> explicit boolean value
```

### 5.3. Assignment

Once a variable exists, its value is changed with the assignment operator `=`:

```text
x = 10;
x = x + 1;
```

> `=` assigns a value, whereas `==` compares two values.

An assignment is itself an expression that produces the assigned value, and it groups from right to left (see [Section 6.5](#65-precedence-and-associativity)), so assignments can be chained:

```text
a = b = c = 0;      >> assigns 0 to c, then to b, then to a
```

### 5.4. Constants

The `constant` modifier defines **read-only** values. It can be used on global variables, on variables inside subprograms and in subprogram parameters.

```text
variable_name : [scope] constant type = value;
```

```text
define procedure assign_offset(x : constant integer, y : integer):
    y = x + 7;          >> valid: 'x' is read-only, 'y' is mutable
end procedure;
```

---

## 6. Operators

### 6.1. Basic Operators

| Category | Operator | Operation |
| :--- | :---: | :--- |
| **Arithmetic** | `+` | Addition (or unary plus) |
| | `-` | Subtraction (or unary minus) |
| | `*` | Multiplication |
| | `//` | Integer division |
| | `/` | Floating-point division |
| | `mod` | Modulo (remainder of integer division) |
| **Relational** | `==` | Equal to |
| | `!=` | Not equal to |
| | `>` | Greater than |
| | `<` | Less than |
| | `>=` | Greater than or equal to |
| | `<=` | Less than or equal to |
| **Logical** | `and` | Logical conjunction (AND) |
| | `or` | Logical disjunction (OR) |
| | `not` | Logical negation (NOT) |
| | `xor` | Exclusive disjunction (XOR) |
| **Subscript** | `[]` | Tuple and table indexing (see [Section 4.5](#45-indexing)) |
| **Pointers and memory** | `@` | Address-of (see [Section 10.1](#101-pointer-operators)) |
| | `~` | Dereference (see [Section 10.1](#101-pointer-operators)) |
| | `allocate` | Heap allocation (see [Section 10.5](#105-dynamic-memory-management)) |
| **Conversion** | `as` | Explicit type conversion (see [Section 4.7](#47-type-conversions-and-strict-typing)) |

**The minus sign.** The operator `-` has two uses. As a binary operator it subtracts (`a - b`). As a unary operator it **negates an expression** (`-x`, `-(a + b)`) or **writes a negative value** (`-5`, `-3.9`); a negative number is therefore the unary minus applied to a literal. Since `--` is the decrement operator, subtracting a negated value is written `a - -b` (with a space) or `a - (-b)`.

**Short-circuit evaluation.** `and` and `or` evaluate from left to right and stop as soon as the result is known. This makes `ptr != null and ~ptr > 0` safe: the pointer is never dereferenced when it is null.

### 6.2. Increment and Decrement

These operators change a variable by one unit. They differ in **which value the expression produces**:

- **Pre-increment / pre-decrement** (`++var`, `--var`): modify the variable first and produce the **updated** value.
- **Post-increment / post-decrement** (`var++`, `var--`): produce the **original** value and then modify the variable.

The following table assumes `x` is `5` before each expression:

| Expression | Value produced | Value of `x` afterwards |
| :---: | :---: | :---: |
| `++x` | 6 | 6 |
| `x++` | 5 | 6 |
| `--x` | 4 | 4 |
| `x--` | 5 | 4 |

> When applied to a pointer variable, `++` and `--` move the stored address by **one element** (`size_of(T)` bytes, see [Section 10.4](#104-pointer-arithmetic)). To increment or decrement the pointed-to value instead, dereference the pointer first (`++~ptr`).

### 6.3. Ternary Operator

The ternary operator evaluates a boolean condition `E` and produces one of two values:

```text
(E) ? true_value : false_value
```

- If `E` is `True`, the expression produces `true_value`.
- Otherwise, it produces `false_value`.

```text
biggest : integer = (a > b) ? a : b;
```

Because the ternary operator has very low precedence (see [Section 6.5](#65-precedence-and-associativity)), neither the condition nor the branches need extra parentheses, and several conditions can be chained:

```text
grade : character = score >= 9 ? 'A' : score >= 7 ? 'B' : 'C';
```

### 6.4. Compound Assignment

A compound assignment applies an arithmetic operation to a variable and stores the result back in the same variable, in a single statement.

| Operator | Equivalent to |
| :---: | :--- |
| `x += n` | `x = x + n` |
| `x -= n` | `x = x - n` |
| `x *= n` | `x = x * n` |
| `x /= n` | `x = x / n` |
| `x //= n` | `x = x // n` |
| `x mod= n` | `x = x mod n` |

> `mod=` is a single operator, so it is written **without a space** between `mod` and `=`.

```text
x += 5;     >> same as: x = x + 5;
x *= 3;     >> same as: x = x * 3;
x //= 2;    >> same as: x = x // 2;
```

### 6.5. Precedence and Associativity

When an expression mixes several operators, two rules decide how it is grouped, and therefore the exact shape of its syntax tree (AST):

- **Precedence** decides which operator takes its operands first. The higher the level, the tighter the operator binds and the earlier it is evaluated.
- **Associativity** breaks the tie between operators of the same level written one after another (`a op1 b op2 c`). Left to right groups the expression as `(a op1 b) op2 c`; right to left groups it as `a op1 (b op2 c)`.

Q-Lang has **14 levels**, listed from the highest precedence (evaluated first) to the lowest:

| Level | Category | Operators | Form | Associativity |
| :---: | :--- | :--- | :--- | :--- |
| **1** | Grouping | `( E )` | Circumfix | — |
| **2** | Postfix and subscript | `[]` · `++` · `--` | Postfix | Left to right (→) |
| **3** | Prefix, pointers and allocation | `++` · `--` · `@` · `~` · `allocate` · `+` · `-` *(unary)* | Unary prefix | Right to left (←) |
| **4** | Type conversion | `as` | Binary infix | Left to right (→) |
| **5** | Multiplicative | `*` · `/` · `//` · `mod` | Binary infix | Left to right (→) |
| **6** | Additive | `+` · `-` | Binary infix | Left to right (→) |
| **7** | Relational | `<` · `<=` · `>` · `>=` | Binary infix | Left to right (→) |
| **8** | Equality | `==` · `!=` | Binary infix | Left to right (→) |
| **9** | Logical negation | `not` | Unary prefix | Right to left (←) |
| **10** | Logical conjunction | `and` | Binary infix | Left to right (→) |
| **11** | Logical exclusive or | `xor` | Binary infix | Left to right (→) |
| **12** | Logical disjunction | `or` | Binary infix | Left to right (→) |
| **13** | Conditional | `(E) ? a : b` | Ternary | Right to left (←) |
| **14** | Assignment | `=` · `+=` · `-=` · `*=` · `/=` · `//=` · `mod=` | Binary infix | Right to left (←) |

**Why this order**

**Grouping, postfix and prefix operators (levels 1–3).** Parentheses always win: they let the programmer turn any subexpression into a single operand before it meets an outer operator. Postfix operators act directly on a primary operand, so they bind tighter than prefix operators. A prefix operator needs the value on its right before it can apply, so prefix operators group from right to left. Together, these rules give:

| Expression | Grouped as | Meaning |
| :--- | :--- | :--- |
| `matrix[i][j]` | `(matrix[i])[j]` | Index the outer container first, then the result |
| `~ptr++` | `~(ptr++)` | Read the pointed value, then advance the pointer |
| `~ptrs[i]` | `~(ptrs[i])` | Index first, then dereference the pointer found |
| `++~ptr` | `++(~ptr)` | Increment the pointed value |
| `-~ptr` | `-(~ptr)` | Negate the pointed value, not the address |

**Conversion (level 4).** `as` sits below the unary operators and above arithmetic. That makes `~ptr as integer` mean `(~ptr) as integer` (convert the dereferenced value, not the pointer) and `x as float / 2.0` mean `(x as float) / 2.0` (convert before dividing, otherwise strict typing would reject the division). It groups from left to right, so `d as integer as double` is `(d as integer) as double`.

**Arithmetic (levels 5–6).** Multiplicative operators bind tighter than additive ones, as in mathematics: `a + b * c` is `a + (b * c)`. Both levels group from left to right because subtraction, division and modulo are not associative: `10 - 3 - 2` is `(10 - 3) - 2`, which is `5` (not `9`), and `20 // 4 // 2` is `(20 // 4) // 2`, which is `2` (not `10`). Left-to-right grouping also keeps floating-point rounding deterministic.

**Comparisons (levels 7–8).** Both sit below arithmetic, so `a + 1 < b * 2` is `(a + 1) < (b * 2)`. Equality sits below the relational operators, so `a < b == c < d` is `(a < b) == (c < d)`. Since both group from left to right, `a == b == True` is `(a == b) == True`, which is valid because `a == b` produces a `boolean`. A numeric chain such as `1 < x < 10` is grouped as `(1 < x) < 10`, which compares a `boolean` with a number; strict typing rejects it, so the correct form is `1 < x and x < 10`.

**Logical operators (levels 9–12).** Unlike the `!` of C, the keyword `not` sits below the comparisons, so `not a == b` is `not (a == b)`; if `not` bound tighter, it would mean `(not a) == b`, a type error whenever `a` is an integer. As a prefix operator it groups from right to left (`not not flag` is `not (not flag)`). Among the binary operators, `and` binds tighter than `xor`, which binds tighter than `or`, following Boolean algebra: `A or B and C` is `A or (B and C)`. They group from left to right, which is what allows short-circuit evaluation in code such as `ptr != null and ~ptr > 0`.

**Ternary (level 13).** Its condition and branches usually contain arithmetic or comparisons, so it sits almost at the bottom and none of them needs parentheses. It groups from right to left, which allows chains in the style of `elseif`: `score >= 9 ? 'A' : score >= 7 ? 'B' : 'C'` is `score >= 9 ? 'A' : (score >= 7 ? 'B' : 'C')`.

**Assignment (level 14).** It has the lowest precedence because it stores the result of a whole expression: in `total += a * b + 1;` the entire right-hand side is reduced to a single value first. It groups from right to left, which allows chained assignments: `a = b = c = 0` is `a = (b = (c = 0))`. Grouping from the left would try to assign to `(a = b)`, which is not a location that can be assigned.

---

## 7. Control Flow

Control-flow constructs decide which statements run and how many times. In every construct, `E` (or `E1`, `E2`, …) stands for a boolean expression.

### 7.1. Conditionals

A conditional executes a block depending on one or more logical expressions.

```text
>> Simple conditional
if E then
    >> statements
end if;
```

```text
>> Conditional with an alternative
if E then
    >> statements
else
    >> else-statements
end if;
```

```text
>> Chained conditional
if E1 then
    >> statements
elseif E2 then
    >> statements
elseif E3 then
    >> statements
else
    >> else-statements
end if;
```

`elseif` is a **single word** and belongs to the same conditional, so the whole chain is closed with one `end if;`. Written separately, `else if` opens a **new** conditional inside the `else` block, which needs its own `end if;`.

### 7.2. While Loop

A `while` loop repeats its block **as long as** the condition `E` is true.

```text
>> Conditional loop
while E loop
    >> statements
end loop;
```

```text
>> Infinite loop
while True loop
    >> statements
end loop;
```

### 7.3. For Loop

A `for` loop iterates sequentially over a discrete range of values defined with `range`. Following standard interval notation, the lower bound is always included (`[`), while the closing delimiter decides whether the upper bound is **excluded** (`)`) or **included** (`]`):

```text
>> Half-open interval [value1, value2): the upper bound is excluded (i < value2)
for variable_name in type range[value1 .. value2) loop
    >> statements
end loop;

>> Closed interval [value1, value2]: the upper bound is included (i <= value2)
for variable_name in type range[value1 .. value2] loop
    >> statements
end loop;
```

| Syntax | Interval | Stop condition | Typical use |
| :--- | :---: | :---: | :--- |
| `range[value1 .. value2)` | Half-open `[a, b)` | `i < value2` | Zero-based indexing and table traversal (`0 .. n`). |
| `range[value1 .. value2]` | Closed `[a, b]` | `i <= value2` | One-based counting (`1 .. 10`) and character ranges (`'a' .. 'z'`). |

**Rules**

1. **Type of the control variable.** The control variable is implicitly declared with the `type` written before `range`. Only discrete types are allowed: `integer`, `long` and `character`.
2. **Scope and immutability.** The control variable exists only inside the loop body (it goes out of scope at `end loop;`) and is read-only, as if it were `constant`: modifying it is a compile-time error.
3. **Bound compatibility.** `value1` and `value2` must have exactly the `type` written before `range`, with no implicit conversions. Literals adopt `type` as long as they fit in its range.
4. **Unit step and empty ranges.** On each iteration the control variable advances by one. If the stop condition already holds at the start (`value1 >= value2` with `[...)`, or `value1 > value2` with `[...]`), the body runs zero times and no error is raised.

```text
>> From 0 to 9 (10 iterations, ideal for table indices)
for i in integer range[0 .. 10) loop
    >> 'i' is an integer and read-only
end loop;

>> From 1 to 10 (10 iterations, upper bound included)
for n in long range[1 .. 10] loop
    >> 'n' is a long
end loop;

>> Characters from 'a' to 'z' (both included)
for c in character range['a' .. 'z'] loop
    >> 'c' is a character
end loop;

>> Variables as bounds
start_idx : integer = 2;
end_idx : integer = 8;

for k in integer range[start_idx .. end_idx) loop
    >> iterates from 2 to 7
end loop;
```

### 7.4. Loop Control and Early Exit

Q-Lang provides dedicated statements to leave a loop or a subprogram before reaching the end of its body:

| Statement | Applies to | Behavior |
| :--- | :--- | :--- |
| `break;` | Loops (`while`, `for`) | Exits the innermost enclosing loop (one nesting level). |
| `return value;` | Functions | Exits the function immediately and returns `value`. |
| `return early;` | Procedures | Exits the procedure immediately, without returning a value. |

```text
while True loop
    if done then
        break;
    end if;
    >> loop body
end loop;

define procedure validate(x : integer):
    if x < 0 then
        return early;
    end if;
    >> remaining logic
end procedure;
```

`break` leaves only the loop it appears in. With nested loops, the outer loop keeps running:

```text
while outer_condition loop
    while inner_condition loop
        if found then
            break;          >> leaves only the inner loop
        end if;
    end loop;
    >> execution continues here, still inside the outer loop
end loop;
```

> **Best practice.** Returning a dummy or residual value from a function only to force an early exit is discouraged. If a subprogram has no meaningful result to produce, make it a `procedure` and use `return early;`.

### 7.5. Labels and Jumps

The `goto` statement transfers execution unconditionally to a label:

```text
goto label_name;
```

A `goto` can only be used **inside a subprogram**, never in the code outside subprograms, and it can only target a label that has been **previously defined**; the compiler rejects jumps to unknown labels. A label can be defined in two ways:

| Form | Where it is written | What it does |
| :--- | :--- | :--- |
| **Compact** | At the target line: `define label name:` | Declares the label and places it at that exact point. |
| **Separate** | Declaration: `define label a, b, c;` outside any subprogram. Placement: `name:` at the target line. | Declares the labels first, so a `goto` can appear **before** the line where the label is placed. |

**Compact form**

```text
define label retry_point:
    >> statements
    if should_retry then
        goto retry_point;
    end if;
```

**Separate form**

```text
>> At the top of the program, outside any subprogram
define label start_section, error_handler;

define procedure process():
    >> ...
    if has_error then
        goto error_handler;
    end if;
    return early;

error_handler:
    >> recovery statements
end procedure;
```

**Punctuation.** Statements and label declarations end with `;` (`goto name;`, `define label a, b;`). The colon `:` appears only where a label is placed (`name:` or `define label name:`).

<!-- TODO(spec): confirm that the target label must be placed in the same subprogram as the `goto`. -->

### 7.6. Empty Blocks

Any block with no statements (a conditional branch, a loop, a function or a procedure) **must** contain the `pass;` statement. Leaving a block empty without `pass;` is a compile-time error. `pass;` tells the compiler to ignore a block that has no statements.

Conversely, `pass;` can only be used **on its own**: if the block contains any other statement, `pass;` is not allowed.

```text
define procedure stub_procedure():
    pass;                 >> valid: the block has no other statement
end procedure;

if E then
    total += 1;
    pass;                 >> error: the block already has a statement
end if;
```

**Functions.** A function whose body is only `pass;` is exempt from the mandatory `return` rule: the compiler ignores the block, so a function can be left as a stub to be implemented later.

```text
define function compute_total(x : integer) : integer
    pass;                 >> valid stub: no 'return' needed
end function;
```

> This rule makes the intent explicit: either the block deliberately does nothing, or its implementation is still pending. An empty block can never be left by accident.

---

## 8. Subprograms

Q-Lang explicitly distinguishes between two kinds of subprograms:

| | **Function** | **Procedure** |
| :--- | :--- | :--- |
| Returns a value | Yes | No |
| Keyword | `define function` | `define procedure` |
| Closed with | `end function;` | `end procedure;` |

### 8.1. Subprogram Definitions

**Function**

```text
define function function_name(param1 : type, param2 : type, ...) : return_type
    >> statements
    return value;
end function;
```

```text
define function adjust_and_sum(x : integer, y : integer) : integer
    x = x - 1;
    y = y + 4;
    return x + y;
end function;
```

**Procedure**

```text
define procedure procedure_name(param1 : type, param2 : type, ...):
    >> statements
end procedure;
```

```text
define procedure bump_values(x : integer, y : integer):
    x = x + 1;
    y = y + 2;
end procedure;
```

<!-- TODO(spec): define parameter-passing semantics (by value or by reference). The examples above modify their parameters. -->

### 8.2. Subprogram Calls

Every invocation uses the keyword `call` followed by the subprogram's name. Arguments, when there are any, are passed with `with args(...)`; a subprogram that takes none is called with just its name:

```text
call subprogram_name with args(arg1, arg2, ...);   >> with arguments
call subprogram_name;                              >> without arguments
```

A call to a function is an expression, so it can appear wherever a value is expected: an assignment, a `return`, a condition or an argument of another call. A call to a procedure produces no value and is always a statement on its own.

> **Mandatory use rule.** Q-Lang **forbids discarding the return value of a function**: calling one as a standalone statement is a semantic error. Either the returned value is used, or the subprogram should be a `procedure`.

```text
>> Function call: the result must be used
id : integer = 789333;
is_true : boolean = call verifying_process with args(id);
total : integer = 1 + call sum_up_to with args(10);

>> Procedure call
x : integer = 4;
y : integer = 3;
call bump_values with args(x, y);

>> Call without arguments
call reset_counters;
```

### 8.3. Entry Point

Every executable Q-Lang program starts in the function `main`, which returns an `integer` that acts as the program's **exit status code**:

```text
define function main() : integer
    >> statements
    return 0;
end function;
```

---

## 9. Visibility and Scope

Q-Lang uses the modifiers `global` and `inherited` to control where a variable lives and which parts of the program can see it. Each of them stores its variables in its own **named space** (`global` and `inherited`), from which the compiler resolves their values. A variable declared without any modifier is simply private to its subprogram.

| Modifier | Declared | Visible in |
| :--- | :--- | :--- |
| *(none)* | Inside a subprogram | Only that subprogram. |
| `inherited` | Inside a subprogram | That subprogram and the subprograms it calls **directly** (one level deep). |
| `global` | Outside any subprogram | The whole program. |

> **Name resolution.** When several variables with the same name could be used at a given point, the compiler picks them in this order of precedence: first the private variable declared in the **current subprogram** (parameters included), then the `inherited` variable, and last the `global` one.

```text
limit : global integer = 10;

define procedure scale():
    limit : integer = 2;    >> hides the global 'limit' inside this procedure
    limit *= 3;             >> modifies the procedure's own 'limit' (now 6)
end procedure;
```

**What can appear outside a subprogram.** Only global variables (declared one by one or with [`declare global`](#93-grouped-declarations)), [label declarations](#75-labels-and-jumps), functions and procedures. Any other statement must be inside a subprogram, and a variable declared outside without `global` is a semantic error.

### 9.1. Global Scope

The `global` modifier is used **outside any function or procedure** and makes the variable visible to the entire program. Both declarations and definitions are allowed.

```text
variable_name : global type = value;            >> mutable global variable
variable_name : global constant type = value;   >> read-only global constant
```

- **Initialization restriction.** A global variable, constant or not, **cannot** be initialized with the result of a subprogram call.
- **Best practice.** Keep mutable global state to a minimum. When a value must be shared by the whole program, define it as a `global constant` with a fixed value. This avoids unexpected behavior and bad practices that depend on global state.

```text
max_users : global constant integer = 100;             >> valid
seed : global integer = call make_seed with args(1);   >> error: call in a global initializer
```

### 9.2. Inherited Scope

By default, a variable declared inside a subprogram without modifiers is **private** to it: the subprograms it calls cannot see it.

The `inherited` modifier is used **exclusively inside a subprogram body** and lets the declaring subprogram share a variable with the subprograms it calls, which **inherit** it without receiving it as an argument:

```text
variable_name : inherited type = value;
```

Four rules define its reach:

1. **Unique name.** An `inherited` name can be declared only once in the whole program. Declaring two `inherited` variables with the same name, in the same subprogram or in different ones, is a compile-time error.
2. **One level deep.** An `inherited` variable is visible in the subprogram that declares it and in the subprograms it calls **directly**. A subprogram called by one of those callees does not see it, because it was not called by the declaring subprogram.
3. **Private names win.** If a directly called subprogram declares its own variable with the same name, that private variable takes precedence, following the name-resolution rule above.
4. **Inherited names win over global ones.** A name may exist both as a `global` and as an `inherited` variable, because each one lives in its own named space. In the declaring subprogram and its direct callees, the `inherited` variable takes precedence. A subprogram two levels away does not see the inherited variable at all, so the same name resolves to the global one.

In the following example, `goo`, called directly by `foo`, uses `x` without receiving it:

```text
define procedure foo():
    x : inherited integer = 4;
    call goo;
end procedure;

define procedure goo():
    x = x + 3;          >> valid: goo is a direct callee of foo (x is now 7)
end procedure;
```

Reaching deeper levels requires an explicit **pointer**. Here `goo` passes the address of `x` to `hoo`, which is two levels away from `foo`:

```text
define procedure goo():
    x = x + 3;                  >> valid: direct callee of foo (x is now 7)
    call hoo with args(@x);     >> 'hoo' is one level further, so it receives a pointer
end procedure;

define procedure hoo(p : integer pointer):
    ~p = ~p * 2;                >> valid: modifies foo's 'x' through the pointer (now 14)
end procedure;
```

Without that pointer, `hoo` cannot reach `x`:

```text
define procedure hoo():
    x = x * 2;          >> error: 'x' is not visible here, hoo is not a direct callee of foo
end procedure;
```

A variable declared without the `inherited` modifier is never shared:

```text
define procedure foo():
    x : integer = 4;    >> private to foo
    call goo;
end procedure;

define procedure goo():
    x = x + 3;          >> error: 'x' is not visible here
end procedure;
```

When the same name is both `global` and `inherited`, the `inherited` one is used in the declaring subprogram and its direct callees:

```text
count : global integer = 100;

define procedure foo():
    count : inherited integer = 1;
    call goo;
end procedure;

define procedure goo():
    count += 1;         >> uses foo's inherited 'count' (now 2), hiding the global one
end procedure;
```

> **Best practice.** Declare variables as close as possible to where they are used or, failing that, at the beginning of the subprogram.

### 9.3. Grouped Declarations

Writing the scope, the `constant` modifier and the type over and over becomes verbose when several variables share them. The `declare` block states those shared parts **once**, in its header, and each entry only supplies what the header leaves out. `declare inherited` is only valid inside a subprogram, just like a single `inherited` declaration. Outside a subprogram, the header must include `global`.

```text
declare [scope] [constant] [type]
(
    entries;
);
```

The three parts of the header can be combined freely or used separately, with one exception: **`constant` requires a type**.

| Header | Shared by all entries | Entry shape |
| :--- | :--- | :--- |
| `declare global` | scope | `name : type = value;` |
| `declare integer` | type | `name = value;` |
| `declare global integer` | scope and type | `name = value;` |
| `declare constant integer` | `constant` and type | `name = value;` |
| `declare global constant integer` | scope, `constant` and type | `name = value;` |
| `declare global constant` | — | **Invalid:** `constant` requires a type. |

```text
>> Scope only: each entry states its own type
declare global
(
    max_retries : integer = 3;
    app_name : string = "Q-Lang";
);

>> Scope and common type (inside a subprogram): entries give only name and value
declare inherited integer
(
    counter = 0;
    limit = 100;
);

>> Scope, constant and type
declare global constant integer
(
    offset = 16;
    stride = 4;
);
```

> A `constant` inside a subprogram behaves like `final` in Java: once initialized it cannot be reassigned, which allows the compiler to apply optimizations at compile time.

---

## 10. Pointers

A pointer stores the **memory address** of a value and gives indirect access to it: reading or changing the pointer's target is done through the pointer itself rather than through the original variable.

### 10.1. Pointer Operators

Q-Lang uses two prefix unary operators for addresses and indirection:

| Operator | Name | Description |
| :---: | :--- | :--- |
| `@` | **Address-of** | Returns the memory address of a variable (`@variable`). |
| `~` | **Dereference** | Accesses the value stored at the address held by a pointer (`~ptr`). |

### 10.2. Pointer Declaration and Definition

Pointers follow the same canonical shape as every other variable, with one addition: a pointer has **two** things that can be constant (the address it stores and the value it points to), and each one has its own `constant` position.

```text
variable_name : [scope] [constant] type [constant] pointer [= value];
```

| `constant` position | What it makes constant | Meaning |
| :--- | :--- | :--- |
| At the front: `constant type pointer` | What the pointer stores | The **address** is fixed: the pointer cannot be redirected. |
| Right before `pointer`: `type constant pointer` | The pointed-to value | The value it points to is **read-only through the pointer**. |

| Declaration | Address | Pointed value |
| :--- | :---: | :---: |
| `p : integer pointer` | can change | can change |
| `p : constant integer pointer` | fixed | can change |
| `p : integer constant pointer` | can change | read-only |
| `p : constant integer constant pointer` | fixed | read-only |

A pointer can be initialized with the address of a variable (`@variable`), with an explicit address written as an integer literal (usually hexadecimal, such as `$7FFF00`), with a heap allocation (`allocate type`, see [Section 10.5](#105-dynamic-memory-management)) or with `null`. A pointer declared without an initial value is `null`.

```text
>> Declaration (the pointer is null)
ptr : [scope] [constant] type [constant] pointer;

>> Definition
ptr : [scope] [constant] type [constant] pointer = @variable;
ptr : [scope] [constant] type [constant] pointer = address_literal;
ptr : [scope] [constant] type [constant] pointer = allocate type;
ptr : [scope] [constant] type [constant] pointer = null;
```

```text
x : integer = 42;
y : integer = 7;

ptr : integer pointer = @x;             >> points to the memory address of 'x'
mmio_ptr : integer pointer = $7FFF00;   >> points to an explicit hexadecimal address

~ptr = 100;                             >> modifies 'x' indirectly (x is now 100)
total : integer = ~ptr + 8;             >> reads the pointed value (total is 108)

fixed : constant integer pointer = @x;
~fixed = 1;                             >> valid: the pointed value can change
fixed = @y;                             >> error: the address is constant

reader : integer constant pointer = @x;
reader = @y;                            >> valid: the pointer can be redirected
~reader = 1;                            >> error: the pointed value is read-only
```

### 10.3. Null Pointer

`null` is the keyword for the **null pointer**: a pointer that points to nothing. It is valid for a pointer of any type.

- **Default value.** A pointer declared without an initial value is automatically `null`, just as an uninitialized `string` is `""` and an uninitialized `tuple` is `()`.
- **Dereferencing.** Dereferencing `null` is a **runtime error**.

```text
ptr : integer pointer;                  >> no initial value: ptr is null
other : integer pointer = null;         >> explicit null pointer

value : integer = ~ptr;                 >> runtime error: dereferencing null

x : integer = 5;
ptr = @x;                               >> now ptr points to 'x'
value = ~ptr;                           >> valid: value is 5
ptr = null;                             >> points to nothing again
```

### 10.4. Pointer Arithmetic

Pointer arithmetic is **scaled by the size of the pointed-to type**: adding an integer offset `n` moves the pointer by `n` whole elements, not by `n` bytes.

```text
new_address = base_address ± (n × size_of(T))
```

> `size_of(T)` denotes the size in bytes of type `T` (see [Section 4.1](#41-basic-types)). It is notation used in this document, not a language operator.

| Pointer type | `size_of(T)` | `ptr + 1` moves | `ptr + n` moves |
| :--- | :---: | :---: | :---: |
| `character pointer` | 1 byte | 1 byte | `n` bytes |
| `integer pointer` | 4 bytes | 4 bytes | `4n` bytes |
| `float pointer` | 4 bytes | 4 bytes | `4n` bytes |
| `boolean pointer` | 4 bytes | 4 bytes | `4n` bytes |
| `long pointer` | 8 bytes | 8 bytes | `8n` bytes |
| `double pointer` | 8 bytes | 8 bytes | `8n` bytes |

**Permitted operations**

| Operation | Syntax | Result |
| :--- | :--- | :--- |
| Offset addition and subtraction | `ptr + n` · `n + ptr` · `ptr - n` · `ptr += n` · `ptr -= n` | A `T pointer` displaced by `n × size_of(T)` bytes. `n` is an `integer`, a `long` or an integer literal. |
| Increment and decrement | `ptr++` · `++ptr` · `ptr--` · `--ptr` | The pointer moves by **one element**. |
| Difference | `ptr2 - ptr1` | The signed distance between them, measured in **elements**. Both pointers must be of exactly the same type. |
| Comparison | `==` · `!=` · `<` · `<=` · `>` · `>=` | Compares addresses. Both pointers must be of exactly the same type; any pointer can also be compared with `null` using `==` and `!=`. |

**Restrictions**

- **No addition of pointers and no scaling.** `ptr1 + ptr2`, or applying `*`, `/`, `//` or `mod` to a pointer, is a semantic error.
- **Strict type matching.** Subtracting or comparing pointers to different types (such as `integer pointer` and `character pointer`) is a semantic error, unless one of them is converted with `as`.
- **Constant addresses.** Applying `++`, `--`, `+=` or `-=` to a pointer with a constant address (`constant T pointer`) is a semantic error. A `T constant pointer` can be moved, because only the pointed-to value is read-only.

```text
char_ptr : character pointer = $1000;
char_ptr += 3;                          >> address is now $1003 (+3 × 1 byte)

int_ptr : integer pointer = $1000;
int_ptr += 3;                           >> address is now $100C (+3 × 4 = 12 bytes)

dbl_ptr : double pointer = $1000;
dbl_ptr++;                              >> address is now $1008 (+1 × 8 bytes)

next_int : integer pointer = int_ptr + 2;
elem_distance : long = next_int - int_ptr;   >> 2 elements (8 bytes apart)
```

### 10.5. Dynamic Memory Management

Local variables live on the call stack and disappear when their subprogram returns. To reserve memory that outlives a subprogram, Q-Lang provides two keywords, **`allocate`** and **`deallocate`**, which manage the **heap** explicitly while keeping full type safety at compile time (no untyped pointers and no manual byte-size calculations).

| Construct | Kind | Behavior |
| :--- | :--- | :--- |
| `allocate type` | Expression | Reserves `size_of(type)` bytes on the heap and returns a `type pointer` to the block. |
| `allocate type[count]` | Expression | Reserves `count × size_of(type)` contiguous bytes and returns a `type pointer` to the first element. |
| `deallocate ptr;` | Statement | Releases the heap block that `ptr` points to and **automatically sets `ptr = null`**. |

**Rules**

1. **Typed result, no casts.** `allocate T` and `allocate T[count]` produce a `T pointer` directly, so no `as` conversion is needed.
2. **Allowed types.** `T` can be any type except a `tuple` or a `table`. To reserve several elements, use the count: `allocate integer[10]`.
3. **Integer count.** In `allocate T[count]`, `count` must be an integer value (`integer`, `long` or an integer literal).
4. **Modifiable operand.** `deallocate ptr;` writes `null` back into `ptr`, so its operand must be a modifiable variable of type `T pointer` or `T constant pointer`, such as a pointer variable or a mutable table element (`ptrs[i]`). Expressions that are not variables (`null`, `ptr + 1`, `@x`) and pointers with a constant address (`constant T pointer`) are rejected.
5. **Automatic nullification.** After the block is released, `ptr` becomes `null`, so it never stays as a dangling pointer.
6. **Uninitialized contents.** Newly allocated memory is **not** zeroed: write to it before reading it.
7. **Manual lifetime.** There is no garbage collector. A block stays alive until it is released with `deallocate`, and losing every pointer to a live block causes a **memory leak**.

**Error conditions**

| Situation | Detected | Result |
| :--- | :--- | :--- |
| `count` is a non-integer expression | Compile time | Semantic error |
| `count` is a constant `<= 0` | Compile time | Semantic error |
| `deallocate` on a non-variable or on a pointer with a constant address | Compile time | Semantic error |
| `count <= 0` computed at runtime, or the heap runs out of memory | Runtime | Runtime error |
| `deallocate` on `null`, on an address not obtained from `allocate` (such as `@x` or `$1000`), or on an interior pointer (`q = p + 1; deallocate q;`) | Runtime | Runtime error |
| A second `deallocate` on the same variable (it is already `null`) | Runtime | Runtime error |
| Dereferencing, or deallocating, an alias of a block that was already released (`q = p; deallocate p;` leaves `q` dangling) | Runtime | Runtime error |

> Unlike C or C++, deallocating `null` is an error. Check `if ptr != null then` before deallocating a pointer that may be `null`.

```text
>> 1. Single element, with automatic nullification
p : integer pointer = allocate integer;
~p = 42;
result : integer = ~p + 8;              >> 50

deallocate p;                           >> frees the block and sets p = null
>> ~p = 10;                             >> runtime error: dereferencing null
>> deallocate p;                        >> runtime error: deallocating null (double free)

>> 2. Contiguous block + pointer arithmetic
n : integer = 4;
buffer : integer pointer = allocate integer[n];

for i in integer range[0 .. n) loop
    ~(buffer + i) = (i + 1) * 10;       >> stores 10, 20, 30, 40
end loop;

third : integer = ~(buffer + 2);        >> 30
deallocate buffer;                      >> frees the block and sets buffer = null

>> 3. Invalid usages
>> bad_type : integer = allocate integer;           >> semantic error: the result is an 'integer pointer'
>> bad_size : double pointer = allocate double[0];  >> semantic error: static count is not positive
>> fixed : constant integer pointer = allocate integer;
>> deallocate fixed;                                >> semantic error: 'fixed' has a constant address
>> deallocate null;                                 >> semantic error: 'null' is not a modifiable variable

x : integer = 5;
not_heap : integer pointer = @x;
>> deallocate not_heap;                             >> runtime error: the address was not allocated on the heap
```

---

## 11. Roadmap

The following parts of the language and its compiler are planned and will be documented in future revisions.

| Feature | Description | Status |
| :--- | :--- | :---: |
| **String operations** | Indexing, concatenation, length and built-in routines for `string`. | 🚧 Planned |
| **Standard runtime library** | Keyboard input, screen output and file I/O routines invoked via `call`. | 🚧 Planned |
| **Compiler documentation** | Project objectives and phase-by-phase description. | 🚧 In progress |

---

## Appendix: Syntax Quick Reference

| Construct | Syntax |
| :--- | :--- |
| Declaration | `x : [scope] [constant] integer;` · `a, b : integer;` |
| Definition | `x : [scope] [constant] integer = 4;` |
| Constant | `x : constant integer = 4;` |
| Global / inherited | `g : global integer = 1;` · `h : inherited integer = 2;` |
| Grouped declaration | `declare inherited constant integer ( a = 1; b = 2; );` |
| Pointer | `p : integer pointer = @x;` · `~p = 10;` |
| Constant pointer | `p : constant integer pointer` (fixed address) · `p : integer constant pointer` (read-only pointed value) |
| Null pointer | `p : integer pointer;` · `p = null;` |
| Pointer arithmetic | `p + 1` (moves `size_of(T)` bytes) · `p += n` · `p2 - p1` |
| Dynamic memory | `p : integer pointer = allocate integer;` · `allocate integer[n]` · `deallocate p;` (frees and sets `p = null`) |
| Comment | `>> text to the end of the line` |
| Integer literals | `42` · `%1010` (binary) · `#755` (octal) · `$FF` (hexadecimal) |
| Real literals | `3.14` · `1.5E10` · `2.0e-3` |
| Character and string literals | `'A'` · `'\n'` · `"text"` · `"a \"quoted\" word"` |
| Type conversion | `x as float` · `price as integer` |
| Tuple and indexing | `t : integer tuple = (1, 2, 3);` · `(5,)` · `x = t[0];` (read-only) |
| Nested types | `integer table[3] tuple` (a tuple of tables of 3 integers) |
| Table and indexing | `v : integer table[3];` · `v : integer table = [1, 2, 3];` · `v[0] = 10;` (read and write) |
| Assignment | `x = x + 1;` · `x += 1;` · `x *= 2;` · `a = b = 0;` |
| Ternary | `(E) ? a : b` |
| Conditional | `if E1 then … elseif E2 then … else … end if;` |
| While loop | `while E loop … end loop;` |
| For loop | `for i in integer range[0 .. 10) loop … end loop;` · `range[1 .. 10]` |
| Early exit | `break;` · `return v;` · `return early;` |
| Label and jump | `define label lbl:` · `goto lbl;` |
| Empty block | `pass;` |
| Function | `define function f(p : type) : type … return v; end function;` |
| Procedure | `define procedure p(x : type): … end procedure;` |
| Function call | `r : type = call f with args(a);` · `return 1 + call f;` |
| Procedure call | `call p with args(a);` · `call p;` |
| Entry point | `define function main() : integer … return 0; end function;` |

<p align="right"><a href="#english">↑ Back to top</a> &nbsp;·&nbsp; <a href="#español">Ir a Español</a></p>

---

<a id="español"></a>

> **Q-Lang es un trabajo en curso.** Los analizadores léxico y sintáctico ya están implementados; las demás fases del compilador y algunas partes de la especificación siguen pendientes. Los elementos marcados con 🚧 se dejan abiertos de forma intencionada y se definirán en futuras revisiones.

## Contenidos

1. [Descripción y arquitectura del compilador](#1-descripción-y-arquitectura-del-compilador)
2. [Visión general del lenguaje](#2-visión-general-del-lenguaje)
3. [Convenciones léxicas](#3-convenciones-léxicas)
   - [3.1. Identificadores](#31-identificadores)
   - [3.2. Estilo de nombrado](#32-estilo-de-nombrado)
   - [3.3. Palabras clave](#33-palabras-clave)
   - [3.4. Sentencias y bloques](#34-sentencias-y-bloques)
   - [3.5. Comentarios y espacios](#35-comentarios-y-espacios)
   - [3.6. Errores léxicos](#36-errores-léxicos)
4. [Sistema de tipos](#4-sistema-de-tipos)
   - [4.1. Tipos básicos](#41-tipos-básicos)
   - [4.2. Cadenas](#42-cadenas)
   - [4.3. Tuplas](#43-tuplas)
   - [4.4. Tablas](#44-tablas)
   - [4.5. Indexación](#45-indexación)
   - [4.6. Punteros](#46-punteros)
   - [4.7. Conversiones de tipo y tipado estricto](#47-conversiones-de-tipo-y-tipado-estricto)
5. [Variables y constantes](#5-variables-y-constantes)
   - [5.1. Declaración](#51-declaración)
   - [5.2. Definición](#52-definición)
   - [5.3. Asignación](#53-asignación)
   - [5.4. Constantes](#54-constantes)
6. [Operadores](#6-operadores)
   - [6.1. Operadores básicos](#61-operadores-básicos)
   - [6.2. Incremento y decremento](#62-incremento-y-decremento)
   - [6.3. Operador ternario](#63-operador-ternario)
   - [6.4. Asignación compuesta](#64-asignación-compuesta)
   - [6.5. Precedencia y asociatividad](#65-precedencia-y-asociatividad)
7. [Control de flujo](#7-control-de-flujo)
   - [7.1. Condicionales](#71-condicionales)
   - [7.2. Bucle while](#72-bucle-while)
   - [7.3. Bucle for](#73-bucle-for)
   - [7.4. Control de bucles y salida anticipada](#74-control-de-bucles-y-salida-anticipada)
   - [7.5. Etiquetas y saltos](#75-etiquetas-y-saltos)
   - [7.6. Bloques vacíos](#76-bloques-vacíos)
8. [Subprogramas](#8-subprogramas)
   - [8.1. Definición de subprogramas](#81-definición-de-subprogramas)
   - [8.2. Llamadas a subprogramas](#82-llamadas-a-subprogramas)
   - [8.3. Punto de entrada](#83-punto-de-entrada)
9. [Visibilidad y ámbito](#9-visibilidad-y-ámbito)
   - [9.1. Ámbito global](#91-ámbito-global)
   - [9.2. Ámbito heredado](#92-ámbito-heredado)
   - [9.3. Declaraciones agrupadas](#93-declaraciones-agrupadas)
10. [Punteros](#10-punteros)
    - [10.1. Operadores de punteros](#101-operadores-de-punteros)
    - [10.2. Declaración y definición de punteros](#102-declaración-y-definición-de-punteros)
    - [10.3. Puntero nulo](#103-puntero-nulo)
    - [10.4. Aritmética de punteros](#104-aritmética-de-punteros)
    - [10.5. Gestión dinámica de memoria](#105-gestión-dinámica-de-memoria)
11. [Hoja de ruta](#11-hoja-de-ruta)
12. [Apéndice: referencia rápida de sintaxis](#apéndice-referencia-rápida-de-sintaxis)

---

## 1. Descripción y arquitectura del compilador

**Q-Lang** (*Quirky Language*) es un lenguaje de programación imperativo y fuertemente tipado, diseñado e implementado como parte de una práctica de **Compiladores**. Este repositorio contiene dos cosas: la **especificación del lenguaje** y la **implementación de su compilador**, `qlangc`.

> 🚧 **Sección en desarrollo.** Próximamente se añadirán aquí los objetivos de la práctica y la descripción detallada de cada fase del compilador.

### Pipeline de compilación

El compilador se organiza en la secuencia clásica de fases. Cada fase recibe la salida de la anterior y notifica su propio tipo de errores.

```mermaid
flowchart LR
    A["Código fuente<br/>Q-Lang"] --> B["Análisis<br/>léxico"]
    B -->|tokens| C["Análisis<br/>sintáctico"]
    C -->|AST| D["Análisis<br/>semántico"]
    D -->|programa validado| E["Generación<br/>de código"]
    E --> F["Código<br/>objetivo"]
```

| Fase | Responsabilidad | Errores típicos que notifica | Estado |
| :--- | :--- | :--- | :---: |
| **Análisis léxico** | Divide el texto fuente en tokens (identificadores, palabras clave, literales, operadores). | Números mal formados, literales sin cerrar, símbolos desconocidos | Implementado |
| **Análisis sintáctico** | Comprueba que la secuencia de tokens respeta la gramática del lenguaje y construye el árbol sintáctico abstracto (AST). | Falta de `;`, bloques sin cerrar | Implementado |
| **Análisis semántico** | Comprueba el significado: nombres declarados, compatibilidad de tipos, reglas de constantes y retorno. | Tipos incompatibles, asignación a una `constant` | 🚧 Pendiente |
| **Generación de código** | Produce el código objetivo del programa validado. | — | 🚧 Pendiente |

### Construir el compilador

`qlangc` está escrito en C++17 con **Flex** (analizador léxico) y **Bison** 3.0 o posterior (analizador sintáctico), y se construye con **GNU Make** 4.3 o posterior. Desde la raíz del repositorio:

```bash
make          # construye build/qlangc
make clean    # borra el directorio build/
```

Solo se vuelven a compilar los ficheros afectados por un cambio. Bison siempre se ejecuta antes de compilar el analizador léxico y `main.cpp`, porque genera `parser.hpp`, que ambos incluyen. El directorio `build/` solo contiene ficheros generados, así que puede borrarse en cualquier momento.

### Uso

```bash
build/qlangc programa.ql             # comprueba el programa
build/qlangc programa.ql --tokens    # además, imprime sus tokens
build/qlangc programa.ql --ast       # además, imprime su árbol sintáctico
```

El fichero debe tener la extensión `.ql` y va delante de las opciones. Las dos opciones pueden usarse a la vez y en cualquier orden. Sin ellas, un programa correcto no imprime nada.

`--tokens` imprime cada token con su línea, su nombre y su texto, y `--ast` imprime el árbol sintáctico, que muestra cómo se agrupa cada expresión. Para este programa:

```text
total : global integer = 1 + 2 * 3;
```

`--tokens` imprime:

```text
1     ID                   total
1     COLON                :
1     KW_GLOBAL            global
1     KW_INT               integer
1     ASSIGN_OP            =
1     INT_LIT              1
1     PLUS_OP              +
1     INT_LIT              2
1     MULT_OP              *
1     INT_LIT              3
1     SEMICOLON            ;
```

Y `--ast` imprime este árbol, donde el producto es hijo de la suma:

```text
Program
  VarDeclaration total global
    BasicType integer
    Binary +
      Literal integer 1
      Binary *
        Literal integer 2
        Literal integer 3
```

Los mensajes de error se escriben en la salida de errores con su número de línea, seguidos del recuento de errores léxicos y sintácticos encontrados. Tras un error sintáctico, el analizador salta hasta el siguiente `;` y continúa, de modo que una sola ejecución puede notificar varios. Un único fallo también puede provocar otros errores en las líneas siguientes, así que conviene corregir primero el primero. El árbol sintáctico solo se imprime cuando no hay errores.

El código de salida indica qué ha ocurrido:

| Código de salida | Significado |
| :---: | :--- |
| `0` | El programa es correcto léxica y sintácticamente. |
| `1` | Errores sintácticos. |
| `2` | El analizador sintáctico se ha quedado sin memoria. |
| `3` | Falta el nombre del fichero. |
| `4` | No se puede abrir el fichero. |
| `5` | Errores léxicos. Este código tiene prioridad sobre los errores sintácticos en el mismo fichero. |
| `6` | Opción desconocida. |
| `7` | El fichero no tiene la extensión `.ql`. |

### Estructura del proyecto

| Ruta | Contenido |
| :--- | :--- |
| `src/lexer/lexer.l` | Analizador léxico: patrones, palabras clave y errores léxicos. |
| `src/parser/parser.y` | Analizador sintáctico: gramática, tabla de precedencia y acciones que construyen el AST. |
| `src/ast/` | Nodos del AST (`ast.hpp`) y cómo se imprimen (`ast.cpp`). |
| `src/main.cpp` | Punto de entrada: opciones de la línea de órdenes y códigos de salida. |
| `docs/grammar.md` | Gramática completa del lenguaje. |
| `tests/` | Programas en Q-Lang para probar el compilador. |
| `Makefile` | Reglas de construcción. |
| `build/` | Ficheros generados y el ejecutable `qlangc`. |

---

## 2. Visión general del lenguaje

### Principios de diseño

- **Imperativo.** Un programa es un conjunto de subprogramas cuyas sentencias leen y modifican el estado.
- **Fuertemente tipado.** Toda variable, parámetro y resultado de función tiene un tipo declarado, y se prohíben las conversiones implícitas entre tipos distintos.
- **Explícito por diseño.** Las funciones (que devuelven un valor) y los procedimientos (que no) son construcciones distintas, toda invocación de un subprograma usa la palabra clave `call`, las conversiones de tipo exigen `as`, y el resultado de una función nunca puede descartarse en silencio.
- **Bloques delimitados por palabras clave.** Los bloques se abren y se cierran con palabras (`then`, `loop`, `end if;`, …) en lugar de llaves o sangrado.
- **Declaraciones uniformes.** Toda variable, sea cual sea su tipo, se declara con la misma forma: `nombre : [ámbito] [constant] tipo`.

### Primer contacto

```text
define function sum_up_to(n : constant integer) : integer
    total : integer = 0;
    i : integer = 1;

    while i <= n loop
        total += i;
        i += 1;
    end loop;

    return total;
end function;

define function main() : integer
    limit : integer = 10;
    result : integer = call sum_up_to with args(limit);

    return (result == 55) ? 0 : 1;
end function;
```

Este pequeño programa ya utiliza el núcleo del lenguaje: definiciones tipadas, un parámetro constante, un bucle `while`, asignación compuesta, una llamada a función cuyo resultado se almacena, el operador ternario y el punto de entrada `main`, que devuelve un código de salida.

---

## 3. Convenciones léxicas

### 3.1. Identificadores

Los identificadores nombran variables, constantes, etiquetas y subprogramas. Siguen estas reglas:

| Regla | Descripción |
| :--- | :--- |
| **Carácter inicial** | Debe ser una letra (`a-z`, `A-Z`) o un guion bajo (`_`). |
| **Resto de caracteres** | Cualquier número de letras, dígitos (`0-9`) o guiones bajos. |
| **Restricciones** | No puede empezar por un dígito, contener espacios ni caracteres especiales (`?`, `*`, …), ni coincidir con una [palabra clave](#33-palabras-clave). |
| **Mayúsculas** | Se distingue entre mayúsculas y minúsculas: `total` y `Total` son dos identificadores distintos. |

**Identificadores válidos:** `my_variable` · `_my_variable` · `_` · `______variable_with_underscores_` · `MyBeautifulVariable` · `iLoveProgrammingLanguages`

Los siguientes nombres no son válidos. Solo el primero es un **error léxico**: en los demás, cada parte es por sí sola un token válido, así que es el **análisis sintáctico** quien los rechaza cuando aparecen donde se espera un único nombre.

| Nombre inválido | Motivo | Cómo lo lee el analizador léxico |
| :--- | :--- | :--- |
| `7MyNewVariable` | Empieza por un dígito | Error léxico |
| `IsThisAValidVariable?` | Contiene `?` | Un identificador y el símbolo `?` |
| `Do*I*Even*Know` | Contiene `*` | Cuatro identificadores separados por `*` |
| `I think this is correct` | Contiene espacios | Cinco identificadores |

### 3.2. Estilo de nombrado

Q-Lang adopta **`snake_case`** (palabras en minúscula separadas por guiones bajos) como convención de nombrado estándar, en la línea de Python.

```text
my_variable
some_random_variable
snake_case_convention
```

> `snake_case` es un **estilo recomendado**, no una regla: busca mantener el código legible y uniforme, pero el compilador **no** lo impone. Nombres como `MyBeautifulVariable` son léxicamente válidos.

### 3.3. Palabras clave

Estas palabras están reservadas y no pueden usarse como identificadores. Distinguen entre mayúsculas y minúsculas: `True` es una palabra clave, mientras que `true` es un identificador corriente.

| Grupo | Palabras clave |
| :--- | :--- |
| **Declaraciones y ámbito** | `define` · `declare` · `function` · `procedure` · `label` · `constant` · `global` · `inherited` |
| **Llamadas a subprogramas** | `call` · `with` · `args` · `return` · `early` |
| **Control de flujo y saltos** | `if` · `then` · `else` · `elseif` · `while` · `for` · `in` · `range` · `loop` · `break` · `goto` · `pass` · `end` |
| **Operadores lógicos, aritméticos y de conversión** | `and` · `or` · `not` · `xor` · `mod` · `as` |
| **Gestión dinámica de memoria** | `allocate` · `deallocate` |
| **Valores literales** | `True` · `False` · `null` |
| **Tipos** | `character` · `integer` · `long` · `float` · `double` · `boolean` · `string` · `tuple` · `table` · `pointer` |

El nombre `main` no es una palabra clave, pero también es especial: identifica la función que actúa como [punto de entrada](#83-punto-de-entrada) del programa.

> Esta es la lista que reconoce el analizador léxico actual. Puede ampliarse a medida que se definan las partes pendientes del lenguaje.

### 3.4. Sentencias y bloques

- Toda **sentencia** termina con un punto y coma (`;`).
- Todo **bloque** se cierra con la palabra `end` seguida de la construcción que cierra, también terminada en `;`.
- Una **expresión** solo puede usarse como sentencia si modifica algo: las asignaciones, simples o compuestas, y `++` / `--`. Una línea como `a + b;` calcula un valor y lo descarta, así que es un error de sintaxis.

| Construcción | Apertura | Cierre |
| :--- | :--- | :--- |
| Condicional | `if E then` | `end if;` |
| Bucle while / for | `while E loop` · `for … loop` | `end loop;` |
| Función | `define function … : tipo_retorno` | `end function;` |
| Procedimiento | `define procedure …:` | `end procedure;` |

### 3.5. Comentarios y espacios

Un comentario empieza por **`>>`** y llega hasta el final de la línea. Puede ocupar una línea entera o ir detrás de una sentencia. No existen comentarios de bloque.

```text
>> Un comentario en su propia línea
total : integer = 20 // 4;     >> un comentario detrás de una sentencia
```

- **No debe confundirse con `//`**, que es el [operador de división entera](#61-operadores-básicos).
- **Dentro de un literal de cadena o de carácter**, `>>` no tiene ningún significado especial: `">> texto"` es una cadena corriente.
- **Los espacios en blanco** (espacios, tabuladores y saltos de línea) solo separan tokens. El compilador los ignora, así que el sangrado es libre y solo sirve para facilitar la lectura.

### 3.6. Errores léxicos

El analizador léxico notifica cada elemento mal formado con su número de línea y **continúa el análisis**, de modo que una sola ejecución muestra todos los errores léxicos que encuentra. Un programa con errores léxicos siempre se rechaza.

| Error | Ejemplos |
| :--- | :--- |
| Número decimal con ceros a la izquierda | `007` |
| Identificador que empieza por un dígito | `7abc` |
| Dígitos que no pertenecen a la base del número | `%102` · `#789` · `$ff` |
| Número real mal formado | `007.5` · `1.5E` |
| Literal de carácter inválido | `''` · `'ab'` · `'\q'` |
| Secuencia de escape inválida en una cadena | `"\q"` |
| Literal de carácter o de cadena sin cerrar en su línea | `'a` · `"texto` |
| Símbolo desconocido | `&` · `!` |

---

## 4. Sistema de tipos

Q-Lang es **fuertemente tipado**: toda variable debe recibir un tipo al declararse, y ese tipo determina cómo se almacena su valor y qué operaciones le son aplicables. Los tipos se dividen en **tipos básicos** (un único valor) y **tipos compuestos** (colecciones y referencias).

### 4.1. Tipos básicos

| Tipo | Tamaño | Descripción | Rango de valores |
| :--- | :---: | :--- | :--- |
| `character` | 1 byte | Un carácter individual. | Un carácter |
| `integer` | 4 bytes | Entero con signo, precisión estándar. | −2³¹ … 2³¹ − 1 |
| `long` | 8 bytes | Entero con signo, precisión extendida. | −2⁶³ … 2⁶³ − 1 |
| `float` | 4 bytes | Número en coma flotante, precisión simple. | ≈ 7 dígitos significativos |
| `double` | 8 bytes | Número en coma flotante, precisión doble. | ≈ 15 dígitos significativos |
| `boolean` | 4 bytes | Valor lógico. | `True` / `False` |

> Los rangos son los habituales para enteros con signo en complemento a dos y coma flotante IEEE 754 de los tamaños indicados. Se confirmarán cuando se implemente la generación de código.

**Booleanos.** Un `boolean` admite los literales `True` y `False`. Cualquier **literal entero** se adapta además a `boolean`: `0` es `False` y cualquier literal distinto de cero es `True`. Las variables y expresiones enteras **no** se convierten implícitamente a `boolean` (véase la [Sección 4.7](#47-conversiones-de-tipo-y-tipado-estricto)).

```text
flag_a : boolean = True;
flag_b : boolean = 0;       >> False
flag_c : boolean = 1;       >> True
flag_d : boolean = 25;      >> True: cualquier literal entero distinto de cero
flag_e : boolean = $0;      >> False: un literal hexadecimal igual a cero
```

**Literales enteros.** Los valores enteros pueden escribirse en cuatro bases. Los decimales no llevan prefijo; el resto usa un prefijo de un carácter seguido de los dígitos de esa base:

| Base | Prefijo | Dígitos | Ejemplo | Valor decimal |
| :--- | :---: | :--- | :--- | :---: |
| Decimal | ninguno | `0`–`9` | `255` | 255 |
| Binario | `%` | `0`–`1` | `%11111111` | 255 |
| Octal | `#` | `0`–`7` | `#377` | 255 |
| Hexadecimal | `$` | `0`–`9`, `A`–`F` | `$FF` | 255 |

```text
mask : integer = %1010;        >> 10
perms : integer = #755;        >> 493
color : integer = $FF8800;     >> 16746496
```

- Los números decimales **no admiten ceros a la izquierda**: `7` es válido y `007` no. Las demás bases sí los admiten (`%0011`, `$0F`).
- Los dígitos hexadecimales se escriben en **mayúscula**: `$FF` es válido y `$ff` no.
- El signo no forma parte del literal: `-5` es el [menos unario](#61-operadores-básicos) aplicado a `5`.

**Literales reales.** Un número real necesita un punto decimal con **dígitos a ambos lados**, y puede ir seguido de un exponente con signo opcional:

| Válidos | Inválidos | Motivo |
| :--- | :--- | :--- |
| `3.14` · `0.5` | `.5` · `3.` | Faltan dígitos a un lado del punto |
| `1.5E10` · `2.0e-3` · `1.5E+05` | `1E5` | El exponente también exige el punto decimal (`1.0E5`) |

**Literales de carácter.** Un carácter se escribe entre comillas simples (`'A'`) y contiene exactamente un carácter ASCII o una secuencia de escape.

**Secuencias de escape.** Son las mismas en los literales de carácter y de cadena. Cualquier otra combinación es un error léxico.

| Secuencia | Significado | Secuencia | Significado |
| :---: | :--- | :---: | :--- |
| `\n` | Salto de línea | `\'` | Comilla simple |
| `\t` | Tabulador | `\"` | Comilla doble |
| `\r` | Retorno de carro | `\\` | Barra invertida |
| `\0` | Carácter nulo | | |

### 4.2. Cadenas

Una `string` es una secuencia de caracteres escrita entre comillas dobles. Debe cerrarse en la misma línea y admite las [secuencias de escape](#41-tipos-básicos) de los literales de carácter.

```text
greeting : string = "Some text";
quoted : string = "She said \"hello\"\n";
```

- **Valor por defecto.** Una `string` declarada sin valor inicial se inicializa automáticamente con la cadena vacía `""`.
- **Operaciones.** 🚧 *Pendiente de definición.*

### 4.3. Tuplas

Una `tuple` es una colección ordenada e **inmutable** de elementos del **mismo tipo**.

```text
variable_name : type tuple = (value1, value2, value3, ...);
```

- **Inmutabilidad.** El contenido de una tupla no puede modificarse en tiempo de ejecución. Sus valores y su longitud quedan fijados y se evalúan en tiempo de compilación.
- **Homogeneidad.** Todos los elementos de una tupla comparten un único tipo, que puede ser básico o compuesto. Esto permite anidar tuplas y tablas dentro de otras tuplas.
- **Tuplas de un elemento.** Necesitan una coma final: `(5,)` es una tupla, mientras que `(5)` es el número 5 entre paréntesis.
- **Tuplas vacías.** Una tupla vacía se escribe `()`. Una tupla declarada sin valor inicial recibe `()` por defecto.
- **Acceso a elementos.** Los elementos se leen mediante indexación en base `0` (`t[i]`), descrita en la [Sección 4.5](#45-indexación).

### 4.4. Tablas

Una `table` es una colección ordenada y **mutable** de tamaño fijo: el equivalente en Q-Lang de un array de longitud fija.

```text
variable_name : type table[size];
variable_name : type table = [value1, value2, value3, ...];
```

- **Tamaño fijo, contenido mutable.** La longitud de una tabla queda fijada al crearla, mientras que sus elementos pueden leerse y reasignarse en tiempo de ejecución.
- **Dimensiones.** Se escriben entre corchetes detrás de `table`. En una **declaración** sin valores iniciales son obligatorias. En una **definición** con valores explícitos, el compilador las **infiere** automáticamente.
- **Acceso a elementos.** Los elementos se leen y modifican mediante indexación en base `0` (`v[i]` y `v[i] = valor`), descrita en la [Sección 4.5](#45-indexación).

**Tupla frente a tabla de un vistazo**

| | `tuple` | `table` |
| :--- | :---: | :---: |
| Delimitadores | `( )` | `[ ]` |
| Elementos mutables en ejecución | No | Sí |
| Longitud fijada al crearse | Sí | Sí |
| Indexación `c[i]` | Solo lectura (R-value) | Lectura y escritura (R-value y L-value) |
| Valor por defecto sin inicializar | `()` | Las dimensiones son obligatorias |

**Tipos anidados**

Los tipos se leen **de izquierda a derecha**: cada palabra envuelve todo lo escrito antes.

```text
grades : integer table[10];                 >> una tabla de 10 enteros
rows : integer table[3] tuple;              >> una tupla de tablas de 3 enteros
matrix : integer table[3] table[2];         >> una tabla de 2 tablas de 3 enteros
```

La indexación empieza por el contenedor exterior, que es el **último** que se escribe. En `matrix[i][j]`, `i` va de `0` a `1` y `j` de `0` a `2`.

### 4.5. Indexación

Los elementos de una `tuple` o de una `table` se acceden con el operador postfijo de subíndice **`[]`**, usando **indexación en base `0`**: las posiciones válidas van de `0` a `longitud - 1`, en consonancia con el rango `range[0 .. longitud)`.

```text
elemento = contenedor[indice];      >> lectura: válida para tuplas y tablas
tabla[indice] = nuevo_valor;        >> escritura: válida solo para tablas que no sean constantes
```

**Reglas**

1. **Tipo del índice.** El índice debe ser un valor entero (`integer`, `long` o un literal entero que se adapte a alguno de ellos). Cualquier otro tipo, como `float` o `boolean`, es un error semántico.
2. **Tipo del resultado.** Indexar una `T tuple` o una `T table` produce un valor de tipo `T`.
3. **Lectura y escritura.** En una tupla, `t[i]` es de solo lectura (un R-value), así que `t[i] = x;` es un error semántico. En una tabla, `v[i]` puede leerse y asignarse (un L-value), salvo que la tabla se haya declarado `constant`.
4. **Contenedores anidados.** Se indexan de izquierda a derecha: `matriz[i][j]` se agrupa como `(matriz[i])[j]`.
5. **Solo tuplas y tablas.** Los punteros no admiten `[]`; se recorren con aritmética de punteros (`~(ptr + i)`, véase la [Sección 10.4](#104-aritmética-de-punteros)).

**Control de límites**

Todo acceso indexado se comprueba, en compilación o en ejecución:

| Índice | Quién lo comprueba | Si queda fuera de rango |
| :--- | :--- | :--- |
| Una expresión constante (`v[3]`, `v[-1]`) sobre un contenedor de longitud conocida estáticamente (siempre en tuplas, y en tablas cuyo tamaño queda fijado en la declaración o definición) | `qlangc`, durante el análisis semántico | Error semántico en compilación. Un índice constante negativo siempre es un error. |
| Una expresión dinámica (`v[i]`) | El código generado, antes de leer o escribir el elemento | Error de ejecución que aborta el programa. |

> Para que la comprobación en ejecución sea posible dentro de subprogramas, una `table` conserva su longitud junto a sus datos.

```text
coords : integer tuple = (10, 20, 30);
primero : integer = coords[0];          >> válido: 10
coords[1] = 99;                         >> error semántico: las tuplas son inmutables
fuera_t : integer = coords[3];          >> error semántico: índice estático 3 fuera de rango [0..2]

notas : integer table = [5, 8, 12];
notas[1] = 10;                          >> válido: notas pasa a ser [5, 10, 12]
notas[0] += notas[2];                   >> válido: notas[0] pasa a valer 17

idx : integer = 4;
val : integer = notas[idx];             >> error de ejecución: índice dinámico 4 fuera de rango [0..2]
```

### 4.6. Punteros

Un `pointer` es una variable cuyo valor es una **dirección de memoria** que apunta a un dato de un tipo determinado:

```text
ptr : type pointer = @variable;
```

Los operadores de punteros (`@` y `~`), el puntero nulo `null`, la declaración e inicialización, la aritmética de punteros y la reserva en el *heap* (`allocate` y `deallocate`) se describen en la [Sección 10](#10-punteros).

### 4.7. Conversiones de tipo y tipado estricto

Q-Lang sigue un modelo de **equivalencia estricta de tipos**, inspirado en Ada: **no existen conversiones implícitas** entre valores de distinto tipo, ni siquiera cuando no habría pérdida de precisión (`integer` a `long`, `float` a `double`).

| Contexto | Regla |
| :--- | :--- |
| **Operadores binarios** (`+` `-` `*` `/` `//` `mod` `==` `!=` `<` `<=` `>` `>=`) | Ambos operandos deben tener exactamente el mismo tipo. La única excepción es la aritmética de punteros (véase la [Sección 10.4](#104-aritmética-de-punteros)). |
| **Asignaciones, inicializaciones y argumentos** | La expresión debe tener exactamente el tipo declarado de su destino. |
| **Condiciones** (`if`, `while`, ternario) | La condición debe ser de tipo `boolean`. |

**Literales universales.** Para evitar conversiones sobre valores constantes, los literales no tienen un tipo fijado de antemano: adoptan el tipo que espera su contexto, siempre que el valor quepa en ese tipo.

- Un **literal entero** (`42`, `%1010`, `#755`, `$FF`) puede actuar como `character`, `integer`, `long` o `boolean` (`0` es `False` y cualquier otro valor es `True`). En la inicialización de un puntero puede actuar además como dirección explícita (`$7FFF00`).
- Un **literal real** (`3.14`) puede actuar como `float` o `double`.
- `null` puede actuar como puntero de cualquier tipo.

```text
a : integer = 10;
b : long = 20;              >> válido: el literal 20 adopta el tipo 'long'
c : long = b + 5;           >> válido: el literal 5 adopta el tipo 'long'

d : long = a + b;           >> error semántico: no se pueden mezclar 'integer' y 'long'
d : long = (a as long) + b; >> válido: conversión explícita

if a then                   >> error semántico: 'a' es 'integer', no 'boolean'
    pass;
end if;

if a != 0 then              >> válido: la comparación produce un 'boolean'
    pass;
end if;
```

**Conversión explícita con `as`.** Para combinar o asignar valores de tipos distintos, el programador solicita la conversión de forma explícita con el operador binario infijo `as`:

```text
expresion as tipo_destino
```

| Conversión | Clase | Comportamiento |
| :--- | :--- | :--- |
| `integer` → `long` | Ensanchamiento | Conserva el valor, extendiendo el signo de 32 a 64 bits. |
| `long` → `integer` | Estrechamiento | Truncamiento binario: descarta los 32 bits más significativos y conserva los 32 bajos, por lo que puede desbordar. |
| `integer` / `long` → `float` / `double` | Conversión real | Da el valor IEEE 754 más cercano; un entero muy grande convertido a `float` puede perder precisión en los dígitos bajos. |
| `float` / `double` → `integer` / `long` | Truncamiento | Trunca hacia cero y descarta la parte fraccionaria: `3.9 as integer` es `3` y `-3.9 as integer` es `-3`. |
| `float` ↔ `double` | Precisión | `float as double` amplía sin pérdida; `double as float` redondea al valor representable en 32 bits más cercano. |
| `character` ↔ `integer` / `long` | Código de carácter | Convierte entre un carácter de 1 byte y su código numérico (ASCII o valor del byte). |
| Numérico → `boolean` | Evaluación lógica | El cero (`0` o `0.0`) da `False`; cualquier otro valor da `True`. |
| `boolean` → `integer` / `long` | Valor numérico | `True` da `1` y `False` da `0`. |
| `T1 pointer` → `T2 pointer` | Reinterpretación | Mantiene la dirección y cambia el tipo con el que se interpreta al desreferenciar (`~`). |
| `T pointer` ↔ `integer` / `long` | Dirección cruda | Obtiene la dirección numérica de un puntero, o construye un puntero a partir de una dirección entera. |
| `string`, `tuple`, `table` ↔ cualquier tipo | No permitida | Error semántico: los tipos estructurados no admiten conversión con `as`. |

```text
precio : double = 19.95;
euros : integer = precio as integer;                     >> 19 (truncado hacia cero)

total : integer = 7;
cantidad : integer = 2;
media : float = (total as float) / (cantidad as float);  >> 3.5

letra : character = 'A';
codigo : integer = letra as integer;                     >> 65

activo : boolean = codigo as boolean;                    >> True
bandera_num : integer = activo as integer;               >> 1

raw_ptr : integer pointer = $7FFF00;
byte_ptr : character pointer = raw_ptr as character pointer;   >> reinterpretación
```

---

## 5. Variables y constantes

Q-Lang distingue entre **declarar** una variable (reservar su identificador y su tipo) y **definirla** (declararla y darle un valor inicial en la misma sentencia).

Toda declaración o definición, **sea cual sea su tipo**, sigue una única forma canónica:

```text
variable_name : [scope] [constant] type;
variable_name : [scope] [constant] type = value;
```

> En las plantillas de sintaxis, los corchetes marcan partes **opcionales** y no deben escribirse, salvo los delimitadores `[ ]` de los literales de tabla, las dimensiones de una tabla, la indexación, `range` y `allocate`. Tanto `[scope]` (`global` o `inherited`, véase la [Sección 9](#9-visibilidad-y-ámbito)) como `[constant]` son opcionales, pero cuando aparecen **deben** respetar ese orden exacto antes de `type`. Los punteros añaden un segundo `constant` opcional, justo antes de `pointer` (véase la [Sección 10](#10-punteros)).

### 5.1. Declaración

```text
>> Declaración individual
variable_name : [scope] [constant] type;

>> Declaración múltiple del mismo tipo
variable1, variable2, variable3 : [scope] [constant] type;
```

```text
x : integer;
y : long;
a, b, c : integer;      >> a, b y c son todas de tipo integer
t, n : long;
```

### 5.2. Definición

Una definición añade un valor inicial a la declaración:

```text
variable_name : [scope] [constant] type = value;
```

```text
x : integer = 4;
y : float = 4.5;
z : boolean = 0;        >> se evalúa como False
w : boolean = True;     >> valor booleano explícito
```

### 5.3. Asignación

Una vez que la variable existe, su valor se modifica con el operador de asignación `=`:

```text
x = 10;
x = x + 1;
```

> `=` asigna un valor, mientras que `==` compara dos valores.

Una asignación es en sí misma una expresión que produce el valor asignado, y se agrupa de derecha a izquierda (véase la [Sección 6.5](#65-precedencia-y-asociatividad)), por lo que pueden encadenarse:

```text
a = b = c = 0;      >> asigna 0 a c, después a b y después a a
```

### 5.4. Constantes

El modificador `constant` define valores **de solo lectura**. Puede usarse en variables globales, en variables dentro de subprogramas y en los parámetros de los subprogramas.

```text
variable_name : [scope] constant type = value;
```

```text
define procedure assign_offset(x : constant integer, y : integer):
    y = x + 7;          >> válido: 'x' es de solo lectura, 'y' es mutable
end procedure;
```

---

## 6. Operadores

### 6.1. Operadores básicos

| Categoría | Operador | Operación |
| :--- | :---: | :--- |
| **Aritméticos** | `+` | Suma (o signo positivo unario) |
| | `-` | Resta (o negación unaria) |
| | `*` | Multiplicación |
| | `//` | División entera |
| | `/` | División en coma flotante |
| | `mod` | Módulo (resto de la división entera) |
| **Relacionales** | `==` | Igual a |
| | `!=` | Distinto de |
| | `>` | Mayor que |
| | `<` | Menor que |
| | `>=` | Mayor o igual que |
| | `<=` | Menor o igual que |
| **Lógicos** | `and` | Conjunción lógica (Y) |
| | `or` | Disyunción lógica (O) |
| | `not` | Negación lógica (NO) |
| | `xor` | Disyunción exclusiva (O exclusivo) |
| **Subíndice** | `[]` | Indexación de tuplas y tablas (véase la [Sección 4.5](#45-indexación)) |
| **Punteros y memoria** | `@` | Obtención de dirección (véase la [Sección 10.1](#101-operadores-de-punteros)) |
| | `~` | Desreferenciación (véase la [Sección 10.1](#101-operadores-de-punteros)) |
| | `allocate` | Reserva en el *heap* (véase la [Sección 10.5](#105-gestión-dinámica-de-memoria)) |
| **Conversión** | `as` | Conversión explícita de tipo (véase la [Sección 4.7](#47-conversiones-de-tipo-y-tipado-estricto)) |

**El signo menos.** El operador `-` tiene dos usos. Como operador binario resta (`a - b`). Como operador unario **niega una expresión** (`-x`, `-(a + b)`) o **escribe un valor negativo** (`-5`, `-3.9`); un número negativo es, por tanto, el menos unario aplicado a un literal. Como `--` es el operador de decremento, restar un valor negado se escribe `a - -b` (con un espacio) o `a - (-b)`.

**Evaluación en cortocircuito.** `and` y `or` evalúan de izquierda a derecha y se detienen en cuanto el resultado queda determinado. Así, `ptr != null and ~ptr > 0` es seguro: el puntero nunca se desreferencia cuando es nulo.

### 6.2. Incremento y decremento

Estos operadores modifican una variable en una unidad. Se diferencian en **qué valor produce la expresión**:

- **Pre-incremento / pre-decremento** (`++var`, `--var`): modifican primero la variable y producen el valor **ya actualizado**.
- **Post-incremento / post-decremento** (`var++`, `var--`): producen el valor **original** y después modifican la variable.

La siguiente tabla supone que `x` vale `5` antes de cada expresión:

| Expresión | Valor producido | Valor de `x` después |
| :---: | :---: | :---: |
| `++x` | 6 | 6 |
| `x++` | 5 | 6 |
| `--x` | 4 | 4 |
| `x--` | 5 | 4 |

> Cuando se aplican a una variable de tipo puntero, `++` y `--` desplazan la dirección almacenada **un elemento** (`tamaño(T)` bytes, véase la [Sección 10.4](#104-aritmética-de-punteros)). Para incrementar o decrementar el valor apuntado, debe desreferenciarse antes el puntero (`++~ptr`).

### 6.3. Operador ternario

El operador ternario evalúa una condición booleana `E` y produce uno de dos valores:

```text
(E) ? true_value : false_value
```

- Si `E` es `True`, la expresión produce `true_value`.
- En caso contrario, produce `false_value`.

```text
biggest : integer = (a > b) ? a : b;
```

Como el operador ternario tiene una precedencia muy baja (véase la [Sección 6.5](#65-precedencia-y-asociatividad)), ni la condición ni las ramas necesitan paréntesis adicionales, y pueden encadenarse varias condiciones:

```text
grade : character = score >= 9 ? 'A' : score >= 7 ? 'B' : 'C';
```

### 6.4. Asignación compuesta

Una asignación compuesta aplica una operación aritmética a una variable y guarda el resultado en ella misma, en una sola instrucción.

| Operador | Equivale a |
| :---: | :--- |
| `x += n` | `x = x + n` |
| `x -= n` | `x = x - n` |
| `x *= n` | `x = x * n` |
| `x /= n` | `x = x / n` |
| `x //= n` | `x = x // n` |
| `x mod= n` | `x = x mod n` |

> `mod=` es un único operador, así que se escribe **sin espacio** entre `mod` y `=`.

```text
x += 5;     >> equivale a: x = x + 5;
x *= 3;     >> equivale a: x = x * 3;
x //= 2;    >> equivale a: x = x // 2;
```

### 6.5. Precedencia y asociatividad

Cuando una expresión mezcla varios operadores, dos reglas deciden cómo se agrupa y, por tanto, la forma exacta de su árbol sintáctico (AST):

- La **precedencia** decide qué operador toma antes sus operandos. Cuanto mayor es el nivel, más fuerte se une el operador y antes se evalúa.
- La **asociatividad** desempata entre operadores del mismo nivel escritos seguidos (`a op1 b op2 c`). De izquierda a derecha agrupa `(a op1 b) op2 c`; de derecha a izquierda agrupa `a op1 (b op2 c)`.

Q-Lang tiene **14 niveles**, ordenados de mayor precedencia (se evalúa primero) a menor:

| Nivel | Categoría | Operadores | Forma | Asociatividad |
| :---: | :--- | :--- | :--- | :--- |
| **1** | Agrupación | `( E )` | Circunfijo | — |
| **2** | Postfijos y subíndice | `[]` · `++` · `--` | Postfijo | Izquierda a derecha (→) |
| **3** | Prefijos, punteros y reserva | `++` · `--` · `@` · `~` · `allocate` · `+` · `-` *(unarios)* | Unario prefijo | Derecha a izquierda (←) |
| **4** | Conversión de tipo | `as` | Binario infijo | Izquierda a derecha (→) |
| **5** | Multiplicativos | `*` · `/` · `//` · `mod` | Binario infijo | Izquierda a derecha (→) |
| **6** | Aditivos | `+` · `-` | Binario infijo | Izquierda a derecha (→) |
| **7** | Relacionales | `<` · `<=` · `>` · `>=` | Binario infijo | Izquierda a derecha (→) |
| **8** | Igualdad | `==` · `!=` | Binario infijo | Izquierda a derecha (→) |
| **9** | Negación lógica | `not` | Unario prefijo | Derecha a izquierda (←) |
| **10** | Conjunción lógica | `and` | Binario infijo | Izquierda a derecha (→) |
| **11** | O exclusivo lógico | `xor` | Binario infijo | Izquierda a derecha (→) |
| **12** | Disyunción lógica | `or` | Binario infijo | Izquierda a derecha (→) |
| **13** | Condicional | `(E) ? a : b` | Ternario | Derecha a izquierda (←) |
| **14** | Asignación | `=` · `+=` · `-=` · `*=` · `/=` · `//=` · `mod=` | Binario infijo | Derecha a izquierda (←) |

**Por qué este orden**

**Agrupación, postfijos y prefijos (niveles 1–3).** Los paréntesis siempre ganan: permiten convertir cualquier subexpresión en un único operando antes de que interactúe con un operador exterior. Los operadores postfijos actúan directamente sobre un operando primario, así que se unen con más fuerza que los prefijos. Un operador prefijo necesita el valor que tiene a su derecha antes de poder aplicarse, por lo que los prefijos se agrupan de derecha a izquierda. Con estas reglas:

| Expresión | Se agrupa como | Significado |
| :--- | :--- | :--- |
| `matriz[i][j]` | `(matriz[i])[j]` | Primero se indexa el contenedor exterior y después el resultado |
| `~ptr++` | `~(ptr++)` | Lee el valor apuntado y después avanza el puntero |
| `~ptrs[i]` | `~(ptrs[i])` | Primero se indexa y después se desreferencia el puntero obtenido |
| `++~ptr` | `++(~ptr)` | Incrementa el valor apuntado |
| `-~ptr` | `-(~ptr)` | Niega el valor apuntado, no la dirección |

**Conversión (nivel 4).** `as` queda por debajo de los unarios y por encima de la aritmética. Por eso `~ptr as integer` significa `(~ptr) as integer` (se convierte el valor desreferenciado, no el puntero) y `x as float / 2.0` significa `(x as float) / 2.0` (se convierte antes de dividir; de lo contrario, el tipado estricto rechazaría la división). Se agrupa de izquierda a derecha, así que `d as integer as double` es `(d as integer) as double`.

**Aritmética (niveles 5–6).** Los multiplicativos se unen con más fuerza que los aditivos, como en matemáticas: `a + b * c` es `a + (b * c)`. Ambos niveles se agrupan de izquierda a derecha porque la resta, la división y el módulo no son asociativos: `10 - 3 - 2` es `(10 - 3) - 2`, es decir, `5` (y no `9`), y `20 // 4 // 2` es `(20 // 4) // 2`, es decir, `2` (y no `10`). Agrupar por la izquierda también mantiene determinista el redondeo en coma flotante.

**Comparaciones (niveles 7–8).** Ambas quedan por debajo de la aritmética, así que `a + 1 < b * 2` es `(a + 1) < (b * 2)`. La igualdad queda por debajo de los relacionales, de modo que `a < b == c < d` es `(a < b) == (c < d)`. Como las dos se agrupan de izquierda a derecha, `a == b == True` es `(a == b) == True`, válido porque `a == b` produce un `boolean`. En cambio, una cadena numérica como `1 < x < 10` se agrupa como `(1 < x) < 10`, que compara un `boolean` con un número; el tipado estricto la rechaza, y la forma correcta es `1 < x and x < 10`.

**Operadores lógicos (niveles 9–12).** A diferencia del `!` de C, la palabra clave `not` queda por debajo de las comparaciones, de modo que `not a == b` es `not (a == b)`; si `not` se uniera con más fuerza, significaría `(not a) == b`, un error de tipos siempre que `a` fuera un entero. Al ser prefijo, se agrupa de derecha a izquierda (`not not flag` es `not (not flag)`). Entre los binarios, `and` se une con más fuerza que `xor`, y este que `or`, siguiendo el álgebra de Boole: `A or B and C` es `A or (B and C)`. Se agrupan de izquierda a derecha, lo que permite la evaluación en cortocircuito en código como `ptr != null and ~ptr > 0`.

**Ternario (nivel 13).** Su condición y sus ramas suelen contener aritmética o comparaciones, por eso queda casi al final y ninguna necesita paréntesis. Se agrupa de derecha a izquierda, lo que permite encadenar condiciones al estilo de `elseif`: `score >= 9 ? 'A' : score >= 7 ? 'B' : 'C'` es `score >= 9 ? 'A' : (score >= 7 ? 'B' : 'C')`.

**Asignación (nivel 14).** Tiene la precedencia más baja porque almacena el resultado de toda una expresión: en `total += a * b + 1;` la parte derecha completa se reduce primero a un único valor. Se agrupa de derecha a izquierda, lo que permite encadenar asignaciones: `a = b = c = 0` es `a = (b = (c = 0))`. Agrupar por la izquierda intentaría asignar a `(a = b)`, que no es una posición donde se pueda asignar.

---

## 7. Control de flujo

Las construcciones de control de flujo deciden qué sentencias se ejecutan y cuántas veces. En todas ellas, `E` (o `E1`, `E2`, …) representa una expresión booleana.

### 7.1. Condicionales

Un condicional ejecuta un bloque en función de una o varias expresiones lógicas.

```text
>> Condicional simple
if E then
    >> sentencias
end if;
```

```text
>> Condicional con alternativa
if E then
    >> sentencias
else
    >> sentencias del else
end if;
```

```text
>> Condicional encadenado
if E1 then
    >> sentencias
elseif E2 then
    >> sentencias
elseif E3 then
    >> sentencias
else
    >> sentencias del else
end if;
```

`elseif` es una **sola palabra** y pertenece al mismo condicional, así que toda la cadena se cierra con un único `end if;`. Escrito por separado, `else if` abre un condicional **nuevo** dentro del bloque `else`, que necesita su propio `end if;`.

### 7.2. Bucle while

Un bucle `while` repite su bloque **mientras** la condición `E` sea verdadera.

```text
>> Bucle condicional
while E loop
    >> sentencias
end loop;
```

```text
>> Bucle infinito
while True loop
    >> sentencias
end loop;
```

### 7.3. Bucle for

Un bucle `for` itera de forma secuencial sobre un rango discreto de valores definido con `range`. Siguiendo la notación habitual de intervalos, el límite inferior siempre está incluido (`[`), mientras que el delimitador de cierre decide si el límite superior queda **excluido** (`)`) o **incluido** (`]`):

```text
>> Intervalo semiabierto [value1, value2): el límite superior se excluye (i < value2)
for variable_name in type range[value1 .. value2) loop
    >> sentencias
end loop;

>> Intervalo cerrado [value1, value2]: el límite superior se incluye (i <= value2)
for variable_name in type range[value1 .. value2] loop
    >> sentencias
end loop;
```

| Sintaxis | Intervalo | Condición de parada | Uso habitual |
| :--- | :---: | :---: | :--- |
| `range[value1 .. value2)` | Semiabierto `[a, b)` | `i < value2` | Indexación en base `0` y recorrido de tablas (`0 .. n`). |
| `range[value1 .. value2]` | Cerrado `[a, b]` | `i <= value2` | Conteos en base `1` (`1 .. 10`) y rangos de caracteres (`'a' .. 'z'`). |

**Reglas**

1. **Tipo de la variable de control.** La variable de control se declara implícitamente con el `type` escrito antes de `range`. Solo se permiten tipos discretos: `integer`, `long` y `character`.
2. **Ámbito e inmutabilidad.** La variable de control existe únicamente dentro del cuerpo del bucle (deja de existir en `end loop;`) y es de solo lectura, como si fuera `constant`: modificarla es un error de compilación.
3. **Compatibilidad de límites.** `value1` y `value2` deben tener exactamente el `type` escrito antes de `range`, sin conversiones implícitas. Los literales adoptan `type` siempre que quepan en su rango.
4. **Paso unitario y rangos vacíos.** En cada iteración la variable de control avanza en una unidad. Si la condición de parada ya se cumple al inicio (`value1 >= value2` con `[...)`, o `value1 > value2` con `[...]`), el cuerpo no se ejecuta ninguna vez y no se produce ningún error.

```text
>> De 0 a 9 (10 iteraciones, ideal para índices de tabla)
for i in integer range[0 .. 10) loop
    >> 'i' es un integer de solo lectura
end loop;

>> De 1 a 10 (10 iteraciones, límite superior incluido)
for n in long range[1 .. 10] loop
    >> 'n' es un long
end loop;

>> Caracteres de 'a' a 'z' (ambos incluidos)
for c in character range['a' .. 'z'] loop
    >> 'c' es un character
end loop;

>> Variables como límites
start_idx : integer = 2;
end_idx : integer = 8;

for k in integer range[start_idx .. end_idx) loop
    >> itera de 2 a 7
end loop;
```

### 7.4. Control de bucles y salida anticipada

Q-Lang dispone de sentencias específicas para abandonar un bucle o un subprograma antes de llegar al final de su cuerpo:

| Sentencia | Se aplica a | Comportamiento |
| :--- | :--- | :--- |
| `break;` | Bucles (`while`, `for`) | Interrumpe el bucle más interno que la contiene (un nivel de anidamiento). |
| `return value;` | Funciones | Abandona la función de inmediato devolviendo `value`. |
| `return early;` | Procedimientos | Abandona el procedimiento de inmediato, sin devolver ningún valor. |

```text
while True loop
    if done then
        break;
    end if;
    >> cuerpo del bucle
end loop;

define procedure validate(x : integer):
    if x < 0 then
        return early;
    end if;
    >> resto de la lógica
end procedure;
```

`break` abandona únicamente el bucle en el que aparece. Con bucles anidados, el bucle exterior sigue ejecutándose:

```text
while outer_condition loop
    while inner_condition loop
        if found then
            break;          >> abandona solo el bucle interior
        end if;
    end loop;
    >> la ejecución continúa aquí, todavía dentro del bucle exterior
end loop;
```

> **Buena práctica.** Se desaconseja devolver un valor residual en una función con el único fin de forzar una salida anticipada. Si un subprograma no tiene un resultado útil que producir, conviene declararlo como `procedure` y usar `return early;`.

### 7.5. Etiquetas y saltos

La sentencia `goto` transfiere la ejecución de forma incondicional a una etiqueta:

```text
goto label_name;
```

Un `goto` solo puede usarse **dentro de un subprograma**, nunca en el código que queda fuera de ellos, y solo puede apuntar a una etiqueta **definida previamente**; el compilador rechaza los saltos a etiquetas desconocidas. Una etiqueta puede definirse de dos maneras:

| Forma | Dónde se escribe | Qué hace |
| :--- | :--- | :--- |
| **Compacta** | En la línea de destino: `define label nombre:` | Declara la etiqueta y la sitúa en ese mismo punto. |
| **Separada** | Declaración: `define label a, b, c;` fuera de cualquier subprograma. Colocación: `nombre:` en la línea de destino. | Declara primero las etiquetas, de modo que un `goto` puede aparecer **antes** de la línea donde se coloca la etiqueta. |

**Forma compacta**

```text
define label retry_point:
    >> sentencias
    if should_retry then
        goto retry_point;
    end if;
```

**Forma separada**

```text
>> Al inicio del programa, fuera de cualquier subprograma
define label start_section, error_handler;

define procedure process():
    >> ...
    if has_error then
        goto error_handler;
    end if;
    return early;

error_handler:
    >> sentencias de recuperación
end procedure;
```

**Puntuación.** Las sentencias y las declaraciones de etiquetas terminan en `;` (`goto nombre;`, `define label a, b;`). Los dos puntos `:` aparecen solo donde se coloca una etiqueta (`nombre:` o `define label nombre:`).

### 7.6. Bloques vacíos

Todo bloque sin sentencias (una rama de condicional, un bucle, una función o un procedimiento) **debe** contener la sentencia `pass;`. Dejar un bloque vacío sin `pass;` es un error de compilación. `pass;` indica al compilador que ignore un bloque que no tiene sentencias.

A la inversa, `pass;` solo puede usarse **en solitario**: si el bloque contiene cualquier otra sentencia, `pass;` no está permitido.

```text
define procedure stub_procedure():
    pass;                 >> válido: el bloque no tiene otras sentencias
end procedure;

if E then
    total += 1;
    pass;                 >> error: el bloque ya contiene una sentencia
end if;
```

**Funciones.** Una función cuyo cuerpo es solo `pass;` queda exenta de la regla de retorno obligatorio: el compilador ignora el bloque, de modo que la función puede dejarse como esqueleto pendiente de implementar.

```text
define function compute_total(x : integer) : integer
    pass;                 >> esqueleto válido: no hace falta 'return'
end function;
```

> Esta norma obliga a dejar clara la intención: o el bloque no hace nada a propósito, o su implementación está todavía pendiente. Un bloque vacío nunca puede quedar así por descuido.

---

## 8. Subprogramas

Q-Lang diferencia explícitamente entre dos tipos de subprogramas:

| | **Función** | **Procedimiento** |
| :--- | :--- | :--- |
| Devuelve un valor | Sí | No |
| Palabra clave | `define function` | `define procedure` |
| Se cierra con | `end function;` | `end procedure;` |

### 8.1. Definición de subprogramas

**Función**

```text
define function function_name(param1 : type, param2 : type, ...) : return_type
    >> sentencias
    return value;
end function;
```

```text
define function adjust_and_sum(x : integer, y : integer) : integer
    x = x - 1;
    y = y + 4;
    return x + y;
end function;
```

**Procedimiento**

```text
define procedure procedure_name(param1 : type, param2 : type, ...):
    >> sentencias
end procedure;
```

```text
define procedure bump_values(x : integer, y : integer):
    x = x + 1;
    y = y + 2;
end procedure;
```

### 8.2. Llamadas a subprogramas

Toda invocación utiliza la palabra clave `call` seguida del nombre del subprograma. Los argumentos, cuando los hay, se pasan con `with args(...)`; un subprograma que no recibe ninguno se llama solo por su nombre:

```text
call subprogram_name with args(arg1, arg2, ...);   >> con argumentos
call subprogram_name;                              >> sin argumentos
```

La llamada a una función es una expresión, así que puede aparecer donde se espere un valor: una asignación, un `return`, una condición o un argumento de otra llamada. La llamada a un procedimiento no produce ningún valor y siempre es una sentencia por sí sola.

> **Regla de uso obligatorio.** Q-Lang **prohíbe descartar el valor de retorno de una función**: invocarla como sentencia suelta es un error semántico. O se usa el valor devuelto, o el subprograma debería ser un `procedure`.

```text
>> Llamada a una función: el resultado debe usarse
id : integer = 789333;
is_true : boolean = call verifying_process with args(id);
total : integer = 1 + call sum_up_to with args(10);

>> Llamada a un procedimiento
x : integer = 4;
y : integer = 3;
call bump_values with args(x, y);

>> Llamada sin argumentos
call reset_counters;
```

### 8.3. Punto de entrada

Todo programa ejecutable en Q-Lang comienza en la función `main`, que devuelve un `integer` que actúa como **código de estado de salida** del programa:

```text
define function main() : integer
    >> sentencias
    return 0;
end function;
```

---

## 9. Visibilidad y ámbito

Q-Lang usa los modificadores `global` e `inherited` para controlar dónde vive una variable y qué partes del programa pueden verla. Cada uno almacena sus variables en su propio **espacio de nombres** (`global` e `inherited`), del que el compilador obtiene sus valores. Una variable declarada sin ningún modificador es, simplemente, privada de su subprograma.

| Modificador | Se declara | Es visible en |
| :--- | :--- | :--- |
| *(ninguno)* | Dentro de un subprograma | Solo ese subprograma. |
| `inherited` | Dentro de un subprograma | Ese subprograma y los subprogramas a los que llama **directamente** (un solo nivel de profundidad). |
| `global` | Fuera de cualquier subprograma | Todo el programa. |

> **Resolución de nombres.** Cuando varias variables con el mismo nombre podrían usarse en un punto dado, el compilador las elige con este orden de prioridad: primero la variable privada declarada en el **subprograma actual** (incluidos sus parámetros), después la variable `inherited` y, por último, la `global`.

```text
limit : global integer = 10;

define procedure scale():
    limit : integer = 2;    >> oculta la 'limit' global dentro de este procedimiento
    limit *= 3;             >> modifica la 'limit' propia del procedimiento (ahora 6)
end procedure;
```

**Qué puede aparecer fuera de un subprograma.** Solo variables globales (declaradas una a una o con [`declare global`](#93-declaraciones-agrupadas)), [declaraciones de etiquetas](#75-etiquetas-y-saltos), funciones y procedimientos. Cualquier otra sentencia debe estar dentro de un subprograma, y una variable declarada fuera sin `global` es un error semántico.

### 9.1. Ámbito global

El modificador `global` se usa **fuera de cualquier función o procedimiento** y hace que la variable sea visible en todo el programa. Se permiten tanto declaraciones como definiciones.

```text
variable_name : global type = value;            >> variable global mutable
variable_name : global constant type = value;   >> constante global de solo lectura
```

- **Restricción de inicialización.** Una variable global, sea o no constante, **no puede** inicializarse con el resultado de una llamada a un subprograma.
- **Buena práctica.** Conviene minimizar el estado global mutable. Cuando haga falta compartir un valor con todo el programa, es preferible definirlo como `global constant` con un valor fijo. Así se evitan comportamientos inesperados y malas prácticas que dependen del estado global.

```text
max_users : global constant integer = 100;             >> válido
seed : global integer = call make_seed with args(1);   >> error: llamada en un inicializador global
```

### 9.2. Ámbito heredado

Por defecto, una variable declarada dentro de un subprograma sin modificadores es **privada** de este: los subprogramas a los que llama no pueden verla.

El modificador `inherited` se usa **exclusivamente dentro del cuerpo de un subprograma** y permite que el subprograma declarante comparta una variable con los subprogramas a los que llama, que la **heredan** sin recibirla como argumento:

```text
variable_name : inherited type = value;
```

Cuatro reglas definen su alcance:

1. **Nombre único.** Un nombre `inherited` solo puede declararse una vez en todo el programa. Declarar dos variables `inherited` con el mismo nombre, en el mismo subprograma o en subprogramas distintos, es un error de compilación.
2. **Un solo nivel de profundidad.** Una variable `inherited` es visible en el subprograma que la declara y en los subprogramas a los que llama **directamente**. Un subprograma llamado por uno de esos receptores no la ve, porque no ha sido llamado por el subprograma declarante.
3. **Los nombres privados prevalecen.** Si un subprograma llamado directamente declara su propia variable con el mismo nombre, esa variable privada tiene prioridad, según la regla de resolución de nombres anterior.
4. **Los nombres heredados prevalecen sobre los globales.** Un nombre puede existir a la vez como variable `global` y como variable `inherited`, porque cada una vive en su propio espacio de nombres. En el subprograma declarante y en sus receptores directos tiene prioridad la variable `inherited`. Un subprograma a dos niveles de distancia no ve la variable heredada, así que el mismo nombre se resuelve hacia la global.

En el siguiente ejemplo, `goo`, llamado directamente por `foo`, usa `x` sin recibirla:

```text
define procedure foo():
    x : inherited integer = 4;
    call goo;
end procedure;

define procedure goo():
    x = x + 3;          >> válido: goo es un receptor directo de foo (x vale 7)
end procedure;
```

Alcanzar niveles más profundos requiere un **puntero** explícito. Aquí `goo` pasa la dirección de `x` a `hoo`, que está a dos niveles de `foo`:

```text
define procedure goo():
    x = x + 3;                  >> válido: receptor directo de foo (x vale 7)
    call hoo with args(@x);     >> 'hoo' está un nivel más allá, así que recibe un puntero
end procedure;

define procedure hoo(p : integer pointer):
    ~p = ~p * 2;                >> válido: modifica la 'x' de foo a través del puntero (ahora 14)
end procedure;
```

Sin ese puntero, `hoo` no puede alcanzar `x`:

```text
define procedure hoo():
    x = x * 2;          >> error: 'x' no es visible aquí, hoo no es un receptor directo de foo
end procedure;
```

Una variable declarada sin el modificador `inherited` nunca se comparte:

```text
define procedure foo():
    x : integer = 4;    >> privada de foo
    call goo;
end procedure;

define procedure goo():
    x = x + 3;          >> error: 'x' no es visible aquí
end procedure;
```

Cuando el mismo nombre es a la vez `global` e `inherited`, se usa el `inherited` en el subprograma declarante y en sus receptores directos:

```text
count : global integer = 100;

define procedure foo():
    count : inherited integer = 1;
    call goo;
end procedure;

define procedure goo():
    count += 1;         >> usa la 'count' heredada de foo (ahora 2), ocultando la global
end procedure;
```

> **Buena práctica.** Se recomienda declarar las variables lo más cerca posible de su uso o, en su defecto, al inicio del subprograma.

### 9.3. Declaraciones agrupadas

Escribir una y otra vez el ámbito, el modificador `constant` y el tipo resulta verboso cuando varias variables los comparten. El bloque `declare` indica esas partes comunes **una sola vez**, en su cabecera, y cada entrada solo aporta lo que la cabecera deja sin decir. `declare inherited` solo es válido dentro de un subprograma, igual que una declaración `inherited` individual. Fuera de un subprograma, la cabecera debe incluir `global`.

```text
declare [scope] [constant] [type]
(
    entradas;
);
```

Las tres partes de la cabecera pueden combinarse libremente o usarse por separado, con una única excepción: **`constant` exige un tipo**.

| Cabecera | Compartido por todas las entradas | Forma de la entrada |
| :--- | :--- | :--- |
| `declare global` | ámbito | `nombre : tipo = valor;` |
| `declare integer` | tipo | `nombre = valor;` |
| `declare global integer` | ámbito y tipo | `nombre = valor;` |
| `declare constant integer` | `constant` y tipo | `nombre = valor;` |
| `declare global constant integer` | ámbito, `constant` y tipo | `nombre = valor;` |
| `declare global constant` | — | **Inválida:** `constant` exige un tipo. |

```text
>> Solo el ámbito: cada entrada indica su propio tipo
declare global
(
    max_retries : integer = 3;
    app_name : string = "Q-Lang";
);

>> Ámbito y tipo común (dentro de un subprograma): las entradas solo dan nombre y valor
declare inherited integer
(
    counter = 0;
    limit = 100;
);

>> Ámbito, constant y tipo
declare global constant integer
(
    offset = 16;
    stride = 4;
);
```

> Una `constant` dentro de un subprograma se comporta como `final` en Java: una vez inicializada no puede reasignarse, lo que permite al compilador aplicar optimizaciones en tiempo de compilación.

---

## 10. Punteros

Un puntero almacena la **dirección de memoria** de un valor y da acceso indirecto a él: leer o modificar el destino del puntero se hace a través del propio puntero y no mediante la variable original.

### 10.1. Operadores de punteros

Q-Lang emplea dos operadores unarios prefijos para direcciones e indirección:

| Operador | Nombre | Descripción |
| :---: | :--- | :--- |
| `@` | **Obtención de dirección** | Devuelve la dirección de memoria de una variable (`@variable`). |
| `~` | **Desreferenciación** | Accede al valor almacenado en la dirección que contiene un puntero (`~ptr`). |

### 10.2. Declaración y definición de punteros

Los punteros siguen la misma forma canónica que el resto de variables, con una adición: un puntero tiene **dos** cosas que pueden ser constantes (la dirección que almacena y el valor al que apunta), y cada una tiene su propia posición de `constant`.

```text
variable_name : [scope] [constant] type [constant] pointer [= value];
```

| Posición de `constant` | Qué vuelve constante | Significado |
| :--- | :--- | :--- |
| Al inicio: `constant type pointer` | Lo que almacena el puntero | La **dirección** es fija: el puntero no puede redirigirse. |
| Justo antes de `pointer`: `type constant pointer` | El valor apuntado | El valor al que apunta es **de solo lectura a través del puntero**. |

| Declaración | Dirección | Valor apuntado |
| :--- | :---: | :---: |
| `p : integer pointer` | puede cambiar | puede cambiar |
| `p : constant integer pointer` | fija | puede cambiar |
| `p : integer constant pointer` | puede cambiar | solo lectura |
| `p : constant integer constant pointer` | fija | solo lectura |

Un puntero puede inicializarse con la dirección de una variable (`@variable`), con una dirección explícita escrita como literal entero (normalmente hexadecimal, como `$7FFF00`), con una reserva en el *heap* (`allocate type`, véase la [Sección 10.5](#105-gestión-dinámica-de-memoria)) o con `null`. Un puntero declarado sin valor inicial es `null`.

```text
>> Declaración (el puntero es null)
ptr : [scope] [constant] type [constant] pointer;

>> Definición
ptr : [scope] [constant] type [constant] pointer = @variable;
ptr : [scope] [constant] type [constant] pointer = address_literal;
ptr : [scope] [constant] type [constant] pointer = allocate type;
ptr : [scope] [constant] type [constant] pointer = null;
```

```text
x : integer = 42;
y : integer = 7;

ptr : integer pointer = @x;             >> apunta a la dirección de memoria de 'x'
mmio_ptr : integer pointer = $7FFF00;   >> apunta a una dirección hexadecimal explícita

~ptr = 100;                             >> modifica 'x' de forma indirecta (x vale ahora 100)
total : integer = ~ptr + 8;             >> lee el valor apuntado (total vale 108)

fixed : constant integer pointer = @x;
~fixed = 1;                             >> válido: el valor apuntado puede cambiar
fixed = @y;                             >> error: la dirección es constante

reader : integer constant pointer = @x;
reader = @y;                            >> válido: el puntero puede redirigirse
~reader = 1;                            >> error: el valor apuntado es de solo lectura
```

### 10.3. Puntero nulo

`null` es la palabra clave del **puntero nulo**: un puntero que no apunta a nada. Es válido para un puntero de cualquier tipo.

- **Valor por defecto.** Un puntero declarado sin valor inicial es automáticamente `null`, igual que una `string` sin inicializar es `""` y una `tuple` sin inicializar es `()`.
- **Desreferenciación.** Desreferenciar `null` es un **error de ejecución**.

```text
ptr : integer pointer;                  >> sin valor inicial: ptr es null
other : integer pointer = null;         >> puntero nulo explícito

value : integer = ~ptr;                 >> error de ejecución: desreferencia de null

x : integer = 5;
ptr = @x;                               >> ahora ptr apunta a 'x'
value = ~ptr;                           >> válido: value vale 5
ptr = null;                             >> vuelve a no apuntar a nada
```

### 10.4. Aritmética de punteros

La aritmética de punteros está **escalada por el tamaño del tipo apuntado**: sumar un desplazamiento entero `n` mueve el puntero `n` elementos completos, no `n` bytes.

```text
nueva_direccion = direccion_base ± (n × tamaño(T))
```

> `tamaño(T)` denota el tamaño en bytes del tipo `T` (véase la [Sección 4.1](#41-tipos-básicos)). Es una notación de este documento, no un operador del lenguaje.

| Tipo de puntero | `tamaño(T)` | `ptr + 1` desplaza | `ptr + n` desplaza |
| :--- | :---: | :---: | :---: |
| `character pointer` | 1 byte | 1 byte | `n` bytes |
| `integer pointer` | 4 bytes | 4 bytes | `4n` bytes |
| `float pointer` | 4 bytes | 4 bytes | `4n` bytes |
| `boolean pointer` | 4 bytes | 4 bytes | `4n` bytes |
| `long pointer` | 8 bytes | 8 bytes | `8n` bytes |
| `double pointer` | 8 bytes | 8 bytes | `8n` bytes |

**Operaciones permitidas**

| Operación | Sintaxis | Resultado |
| :--- | :--- | :--- |
| Suma y resta de desplazamiento | `ptr + n` · `n + ptr` · `ptr - n` · `ptr += n` · `ptr -= n` | Un `T pointer` desplazado `n × tamaño(T)` bytes. `n` es un `integer`, un `long` o un literal entero. |
| Incremento y decremento | `ptr++` · `++ptr` · `ptr--` · `--ptr` | El puntero se mueve **un elemento**. |
| Diferencia | `ptr2 - ptr1` | La distancia con signo entre ambos, medida en **elementos**. Los dos punteros deben ser exactamente del mismo tipo. |
| Comparación | `==` · `!=` · `<` · `<=` · `>` · `>=` | Compara direcciones. Los dos punteros deben ser exactamente del mismo tipo; cualquier puntero puede compararse además con `null` mediante `==` y `!=`. |

**Restricciones**

- **Sin suma de punteros ni escalado.** `ptr1 + ptr2`, o aplicar `*`, `/`, `//` o `mod` a un puntero, es un error semántico.
- **Tipos estrictamente iguales.** Restar o comparar punteros a tipos distintos (como `integer pointer` y `character pointer`) es un error semántico, salvo que uno de ellos se convierta con `as`.
- **Direcciones constantes.** Aplicar `++`, `--`, `+=` o `-=` a un puntero con dirección constante (`constant T pointer`) es un error semántico. Un `T constant pointer` sí puede desplazarse, porque solo es de solo lectura el valor apuntado.

```text
char_ptr : character pointer = $1000;
char_ptr += 3;                          >> la dirección pasa a ser $1003 (+3 × 1 byte)

int_ptr : integer pointer = $1000;
int_ptr += 3;                           >> la dirección pasa a ser $100C (+3 × 4 = 12 bytes)

dbl_ptr : double pointer = $1000;
dbl_ptr++;                              >> la dirección pasa a ser $1008 (+1 × 8 bytes)

next_int : integer pointer = int_ptr + 2;
elem_distance : long = next_int - int_ptr;   >> 2 elementos (8 bytes de separación)
```

### 10.5. Gestión dinámica de memoria

Las variables locales viven en la pila de llamadas y desaparecen cuando termina su subprograma. Para reservar memoria que sobreviva a un subprograma, Q-Lang ofrece dos palabras clave, **`allocate`** y **`deallocate`**, que gestionan el **heap** de forma explícita manteniendo toda la seguridad de tipos en compilación (sin punteros sin tipo y sin cálculos manuales de tamaños en bytes).

| Construcción | Naturaleza | Comportamiento |
| :--- | :--- | :--- |
| `allocate type` | Expresión | Reserva `tamaño(type)` bytes en el *heap* y devuelve un `type pointer` al bloque. |
| `allocate type[count]` | Expresión | Reserva `count × tamaño(type)` bytes contiguos y devuelve un `type pointer` al primer elemento. |
| `deallocate ptr;` | Sentencia | Libera el bloque del *heap* al que apunta `ptr` y **asigna automáticamente `ptr = null`**. |

**Reglas**

1. **Resultado tipado, sin conversiones.** `allocate T` y `allocate T[count]` producen directamente un `T pointer`, así que no hace falta ninguna conversión con `as`.
2. **Tipos permitidos.** `T` puede ser cualquier tipo excepto una `tuple` o una `table`. Para reservar varios elementos se usa el contador: `allocate integer[10]`.
3. **Contador entero.** En `allocate T[count]`, `count` debe ser un valor entero (`integer`, `long` o un literal entero).
4. **Operando modificable.** `deallocate ptr;` escribe `null` de vuelta en `ptr`, por lo que su operando debe ser una variable modificable de tipo `T pointer` o `T constant pointer`, como una variable puntero o un elemento mutable de una tabla (`ptrs[i]`). Se rechazan las expresiones que no son variables (`null`, `ptr + 1`, `@x`) y los punteros con dirección constante (`constant T pointer`).
5. **Anulación automática.** Tras liberar el bloque, `ptr` pasa a ser `null`, así que nunca queda como puntero colgante.
6. **Contenido sin inicializar.** La memoria recién reservada **no** se pone a cero: hay que escribir en ella antes de leerla.
7. **Ciclo de vida manual.** No hay recolector de basura. Un bloque sigue vivo hasta que se libera con `deallocate`, y perder todos los punteros a un bloque vivo provoca una **fuga de memoria**.

**Condiciones de error**

| Situación | Se detecta | Resultado |
| :--- | :--- | :--- |
| `count` es una expresión no entera | Compilación | Error semántico |
| `count` es una constante `<= 0` | Compilación | Error semántico |
| `deallocate` sobre algo que no es una variable o sobre un puntero con dirección constante | Compilación | Error semántico |
| `count <= 0` calculado en ejecución, o el *heap* se queda sin memoria | Ejecución | Error de ejecución |
| `deallocate` sobre `null`, sobre una dirección no obtenida con `allocate` (como `@x` o `$1000`) o sobre un puntero interior (`q = p + 1; deallocate q;`) | Ejecución | Error de ejecución |
| Un segundo `deallocate` sobre la misma variable (ya es `null`) | Ejecución | Error de ejecución |
| Desreferenciar, o liberar, un alias de un bloque ya liberado (`q = p; deallocate p;` deja a `q` colgando) | Ejecución | Error de ejecución |

> A diferencia de C o C++, liberar `null` es un error. Comprueba `if ptr != null then` antes de liberar un puntero que pueda ser `null`.

```text
>> 1. Un solo elemento, con anulación automática
p : integer pointer = allocate integer;
~p = 42;
resultado : integer = ~p + 8;           >> 50

deallocate p;                           >> libera el bloque y asigna p = null
>> ~p = 10;                             >> error de ejecución: desreferencia de null
>> deallocate p;                        >> error de ejecución: liberar null (doble liberación)

>> 2. Bloque contiguo + aritmética de punteros
n : integer = 4;
buffer : integer pointer = allocate integer[n];

for i in integer range[0 .. n) loop
    ~(buffer + i) = (i + 1) * 10;       >> almacena 10, 20, 30, 40
end loop;

tercero : integer = ~(buffer + 2);      >> 30
deallocate buffer;                      >> libera el bloque y asigna buffer = null

>> 3. Usos inválidos
>> mal_tipo : integer = allocate integer;           >> error semántico: el resultado es un 'integer pointer'
>> mal_tam : double pointer = allocate double[0];   >> error semántico: contador estático no positivo
>> fixed : constant integer pointer = allocate integer;
>> deallocate fixed;                                >> error semántico: 'fixed' tiene dirección constante
>> deallocate null;                                 >> error semántico: 'null' no es una variable modificable

x : integer = 5;
no_heap : integer pointer = @x;
>> deallocate no_heap;                              >> error de ejecución: la dirección no se reservó en el heap
```

---

## 11. Hoja de ruta

Las siguientes partes del lenguaje y de su compilador están previstas y se documentarán en futuras revisiones.

| Característica | Descripción | Estado |
| :--- | :--- | :---: |
| **Operaciones sobre cadenas** | Indexación, concatenación, longitud y rutinas nativas para `string`. | 🚧 Planificado |
| **Biblioteca estándar de ejecución** | Entrada por teclado, salida por pantalla y E/S de ficheros invocadas mediante `call`. | 🚧 Planificado |
| **Documentación del compilador** | Objetivos de la práctica y descripción fase a fase. | 🚧 En curso |

---

## Apéndice: referencia rápida de sintaxis

| Construcción | Sintaxis |
| :--- | :--- |
| Declaración | `x : [scope] [constant] integer;` · `a, b : integer;` |
| Definición | `x : [scope] [constant] integer = 4;` |
| Constante | `x : constant integer = 4;` |
| Global / inherited | `g : global integer = 1;` · `h : inherited integer = 2;` |
| Declaración agrupada | `declare inherited constant integer ( a = 1; b = 2; );` |
| Puntero | `p : integer pointer = @x;` · `~p = 10;` |
| Puntero constante | `p : constant integer pointer` (dirección fija) · `p : integer constant pointer` (valor apuntado de solo lectura) |
| Puntero nulo | `p : integer pointer;` · `p = null;` |
| Aritmética de punteros | `p + 1` (desplaza `tamaño(T)` bytes) · `p += n` · `p2 - p1` |
| Memoria dinámica | `p : integer pointer = allocate integer;` · `allocate integer[n]` · `deallocate p;` (libera y asigna `p = null`) |
| Comentario | `>> texto hasta el final de la línea` |
| Literales enteros | `42` · `%1010` (binario) · `#755` (octal) · `$FF` (hexadecimal) |
| Literales reales | `3.14` · `1.5E10` · `2.0e-3` |
| Literales de carácter y cadena | `'A'` · `'\n'` · `"texto"` · `"una \"cita\" breve"` |
| Conversión de tipo | `x as float` · `precio as integer` |
| Tupla e indexación | `t : integer tuple = (1, 2, 3);` · `(5,)` · `x = t[0];` (solo lectura) |
| Tipos anidados | `integer table[3] tuple` (una tupla de tablas de 3 enteros) |
| Tabla e indexación | `v : integer table[3];` · `v : integer table = [1, 2, 3];` · `v[0] = 10;` (lectura y escritura) |
| Asignación | `x = x + 1;` · `x += 1;` · `x *= 2;` · `a = b = 0;` |
| Ternario | `(E) ? a : b` |
| Condicional | `if E1 then … elseif E2 then … else … end if;` |
| Bucle while | `while E loop … end loop;` |
| Bucle for | `for i in integer range[0 .. 10) loop … end loop;` · `range[1 .. 10]` |
| Salida anticipada | `break;` · `return v;` · `return early;` |
| Etiqueta y salto | `define label lbl:` · `goto lbl;` |
| Bloque vacío | `pass;` |
| Función | `define function f(p : type) : type … return v; end function;` |
| Procedimiento | `define procedure p(x : type): … end procedure;` |
| Llamada a función | `r : type = call f with args(a);` · `return 1 + call f;` |
| Llamada a procedimiento | `call p with args(a);` · `call p;` |
| Punto de entrada | `define function main() : integer … return 0; end function;` |

<p align="right"><a href="#español">↑ Volver arriba</a> &nbsp;·&nbsp; <a href="#english">Go to English</a></p>