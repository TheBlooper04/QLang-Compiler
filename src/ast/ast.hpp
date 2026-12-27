#ifndef AST_HPP
#define AST_HPP

#include <string>
#include <vector>

enum class BasicDataType {
    INTEGER,
    LONG,
    CHAR,
    BOOL,
    FLOAT,
    DOUBLE,
    STRING
};

enum class LiteralType {
    INTEGER,
    CHAR,
    BOOL,
    FLOAT,
    STRING,
    NULL_VALUE
};

enum class UnaryOP {
    PLUS,
    MINUS,
    NOT,
    DEREFERENCE,
    ADDRESSOF
};

enum class BinaryOP {
    PLUS,
    MINUS,
    MULT,
    DIV,
    INTEGER_DIV,
    MOD,
    EQ,
    NE,
    LT,
    GT,
    LE,
    GE,
    AND,
    OR,
    XOR
};

enum class AssignOP {
    ASSIGN,
    ADD_ASSIGN,
    SUB_ASSIGN,
    MULT_ASSIGN,
    DIV_ASSIGN,
    INTEGER_DIV_ASSIGN,
    MOD_ASSIGN
};

enum class ScopeType {
    PRIVATE,
    INHERITED,
    GLOBAL
};

struct Node {
    int line;

    virtual void print(int level) const = 0;
};

struct Expression : Node {

};

struct Type : Node {

};

struct Statement : Node {

};

struct Literal : Expression {
    LiteralType type;
    std::string value;

    void print(int level) const override;
};

struct Variable : Expression {
    std::string name;

    void print(int level) const override;

};

struct Assignment : Expression {
    Expression *target;
    AssignOP op;
    Expression *value;

    void print(int level) const override;
};

struct Unary : Expression {
    UnaryOP op;
    Expression *operand;

    void print(int level) const override;
};

struct Binary : Expression {
    BinaryOP op;
    Expression *left;
    Expression *right;

    void print(int level) const override;
};

struct Ternary : Expression {
    Expression *condition;
    Expression *true_value;
    Expression *false_value;

    void print(int level) const override;
};

struct IncrementDecrement : Expression {
    bool is_increment;
    bool is_prefix;
    Expression *operand;

    void print(int level) const override;
};

struct Indexing : Expression {
    Expression *structure;
    Expression *index;

    void print(int level) const override;
};

struct Conversion : Expression {
    Expression *expr;
    Type *new_type;

    void print(int level) const override;
};

struct Call : Expression {
    std::string name;
    std::vector<Expression*> args;

    void print(int level) const override;
};

struct Allocate : Expression {
    Type *type;
    Expression* num_elements = nullptr;
    
    void print(int level) const override;
};

struct TableLiteral : Expression {
    std::vector<Expression*> elements;

    void print(int level) const override;
};

struct TupleLiteral : Expression {
    std::vector<Expression*> elements;

    void print(int level) const override;
};

struct BasicType : Type {
    BasicDataType type;

    void print(int level) const override;
};

struct TableType : Type {
    Expression *size = nullptr;
    Type *item_type;

    void print(int level) const override;
};

struct TupleType : Type {
    Type *item_type;

    void print(int level) const override;
};

struct PointerType : Type {
    Type *target_type;
    bool is_constant;

    void print(int level) const override;
};

struct While : Statement {
    Expression *cond;
    std::vector<Statement*> body;

    void print(int level) const override;
};

struct StatementExpr : Statement {
    Expression* expr;

    void print(int level) const override;
};

struct For : Statement {
    std::string var;
    Type *var_type;
    Expression *start;
    Expression *end;
    bool end_included;
    std::vector<Statement*> body;

    void print(int level) const override;
};

struct ElseIf : Statement {
    Expression *cond;
    std::vector<Statement*> body;

    void print(int level) const override;
};

struct If : Statement {
    Expression *cond;
    std::vector<Statement*> body;
    std::vector<ElseIf> elseif_blocks;
    std::vector<Statement*> else_body;

    void print(int level) const override;
};

struct Return : Statement {
    Expression *value = nullptr;

    void print(int level) const override;
};

struct Break : Statement {
    void print(int level) const override;
};

struct Goto : Statement {
    std::string label;

    void print(int level) const override;
};

struct Label : Statement {
    std::string name;
    bool is_declaration;

    void print(int level) const override;
};

struct Deallocate : Statement {
    Expression *expr;

    void print(int level) const override;
};

struct VarDeclaration : Statement {
    std::string name;
    ScopeType scope;
    bool is_constant;
    Type *type;
    Expression *init_value = nullptr;

    void print(int level) const override;
};

struct LabelDeclaration : Statement {
    std::vector<std::string> labels;

    void print(int level) const override;
};

struct Parameter : Node {
    std::string name;
    Type *type;
    bool is_constant;

    void print(int level) const override;
};

struct Subprogram : Statement {
    std::string name;
    std::vector<Parameter*> params;
    Type *return_type = nullptr;
    std::vector<Statement*> body;

    void print(int level) const override;
};

struct Program : Node {
    std::vector<Statement*> statements;

    void print(int level) const override;
};

#endif