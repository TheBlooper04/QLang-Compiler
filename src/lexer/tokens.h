/**
 * @file tokens.h
 * @brief Token kinds shared by the Q-Lang scanner and its callers.
 *
 * Temporary header: it will be replaced by the one Bison generates from
 * the %token declarations in parser.y.
 */
#ifndef TOKENS_H
#define TOKENS_H

/**
 * @brief Token kinds returned by yylex().
 *
 * yylex() returns 0 at end of file. Numbering starts at 258 because Bison
 * reserves all lower values.
 *
 * Whitespace and comments are discarded by the scanner, so they have no
 * token. Lexemes are classified by spelling only: the parser resolves
 * their role (e.g. prefix or postfix `++`).
 */
enum Token {
    // Declaration and scope keywords
    KW_DEFINE = 258,
    KW_DECLARE,
    KW_FUNCTION,
    KW_PROCEDURE,
    KW_LABEL,
    KW_CONST,
    KW_GLOBAL,
    KW_INHERITED,

    // Subprogram call and return keywords
    KW_CALL,
    KW_WITH,
    KW_ARGS,
    KW_RETURN,
    KW_EARLY,

    // Control flow and jump keywords
    KW_IF,
    KW_THEN,
    KW_ELSE,
    KW_WHILE,
    KW_FOR,
    KW_IN,
    KW_RANGE,
    KW_LOOP,
    KW_BREAK,
    KW_GOTO,
    KW_PASS,
    KW_END,

    // Logical, arithmetic and conversion keywords
    KW_AND,
    KW_OR,
    KW_NOT,
    KW_XOR,
    KW_MOD,
    KW_AS,

    // Memory management keywords
    KW_ALLOCATE,
    KW_DEALLOCATE,

    // Literal value keywords
    KW_TRUE,
    KW_FALSE,
    KW_NULL,

    // Type keywords
    KW_CHAR,
    KW_INT,
    KW_LONG,
    KW_FLOAT,
    KW_DOUBLE,
    KW_BOOL,
    KW_STR,
    KW_TUPLE,
    KW_TABLE,
    KW_POINTER,

    // Arithmetic operators
    PLUS_OP,            ///< `+`, unary or binary
    MINUS_OP,           ///< `-`, unary or binary
    MULT_OP,            ///< `*`
    DIV_OP,             ///< `/`, floating-point division
    INT_DIV_OP,         ///< Integer division
    INC_OP,             ///< `++`, prefix or postfix
    DECR_OP,            ///< `--`, prefix or postfix

    // Comparison operators
    EQ_OP,              ///< `==`
    NE_OP,              ///< `!=`
    LT_OP,              ///< `<`
    LE_OP,              ///< `<=`
    GT_OP,              ///< `>`
    GE_OP,              ///< `>=`

    // Assignment operators
    ASSIGN_OP,          ///< `=`
    ADD_ASSIGN_OP,      ///< `+=`
    SUB_ASSIGN_OP,      ///< `-=`
    MULT_ASSIGN_OP,      ///< `*=`
    DIV_ASSIGN_OP,      ///< `/=`
    INT_DIV_ASSIGN_OP,  ///< Integer division and assignment
    MOD_ASSIGN_OP,      ///< `mod=`

    // Pointer operators
    ADDRESS_OP,         ///< `@`, address-of
    DEREF_OP,           ///< `~`, dereference

    // Punctuation
    QMARK,              ///< `?`, ternary operator
    LPAREN,             ///< `(`
    RPAREN,             ///< `)`, also closes a half-open range
    LBRACKET,           ///< `[`
    RBRACKET,           ///< `]`
    SEMICOLON,          ///< `;`
    COLON,              ///< `:`
    COMMA,              ///< `,`
    DOTDOT,             ///< `..`, separates range bounds

    // Identifiers and literals (these carry a semantic value)
    ID,                 ///< Variable, label or subprogram name
    INT_LIT,            ///< Decimal, binary, octal or hexadecimal integer
    REAL_LIT,           ///< Number with a decimal point
    STR_LIT,            ///< Double-quoted string
    CHAR_LIT            ///< Single-quoted character
};

#endif // TOKENS_H