#include <cstdio>
#include "ast.hpp"

static void indent(int level) {
    printf("%*s", level * 2, "");
}

static const char* to_text(LiteralType type) {
    switch(type) {
        case LiteralType::INTEGER: return "integer";
        case LiteralType::FLOAT: return "float";
        case LiteralType::CHAR: return "char";
        case LiteralType::BOOL: return "bool";
        case LiteralType::STRING: return "string";
        case LiteralType::NULL_VALUE: return "null";
    }
    return "Unknown value";
}

static const char* to_text(UnaryOP op) {
    switch(op) {
        case UnaryOP::PLUS: return "+";
        case UnaryOP::MINUS: return "-";
        case UnaryOP::NOT: return "not";
        case UnaryOP::ADDRESSOF: return "@";
        case UnaryOP::DEREFERENCE: return "~";
    }
    return "Unknown value";
}

static const char* to_text(AssignOP op) {
    switch(op) {
        case AssignOP::ASSIGN: return "=";
        case AssignOP::ADD_ASSIGN: return "+=";
        case AssignOP::SUB_ASSIGN: return "-=";
        case AssignOP::MULT_ASSIGN: return "*=";
        case AssignOP::DIV_ASSIGN: return "/=";
        case AssignOP::MOD_ASSIGN: return "mod=";
        case AssignOP::INTEGER_DIV_ASSIGN: return "//=";
    }
    return "Unknown value";
}

static const char* to_text(BinaryOP op) {
    switch(op) {
        case BinaryOP::PLUS: return "+";
        case BinaryOP::MINUS: return "-";
        case BinaryOP::DIV: return "/";
        case BinaryOP::INTEGER_DIV: return "//";
        case BinaryOP::MULT: return "*";
        case BinaryOP::MOD: return "mod";
        case BinaryOP::EQ: return "==";
        case BinaryOP::NE: return "!=";
        case BinaryOP::LT: return "<";
        case BinaryOP::LE: return "<=";
        case BinaryOP::GT: return ">";
        case BinaryOP::GE: return ">=";
        case BinaryOP::AND: return "and";
        case BinaryOP::OR: return "or";
        case BinaryOP::XOR: return "xor";
    }
    return "Unknown value";
}

static const char* to_text(ScopeType scope) {
    switch(scope) {
        case ScopeType::GLOBAL: return "global";
        case ScopeType::INHERITED: return "inherited";
        case ScopeType::PRIVATE: return "private";
    }
    return "Unknown value";
}

static const char* to_text(BasicDataType type) {
    switch(type) {
        case BasicDataType::INTEGER: return "integer";
        case BasicDataType::LONG: return "long";
        case BasicDataType::CHAR: return "char";
        case BasicDataType::FLOAT: return "float";
        case BasicDataType::DOUBLE: return "double";
        case BasicDataType::STRING: return "string";
        case BasicDataType::BOOL: return "boolean";
    }
    return "Unknown value";
}

static void print_body(const char *label, const std::vector<Statement*> &body, int level) {
    if(!body.empty()) {
        indent(level);
        printf("%s\n", label);
        for(Statement *stmt : body) {
            stmt->print(level + 1);
        }
    }
}

void Literal::print(int level) const {
    indent(level);
    printf("Literal %s %s\n", to_text(type), value.c_str());
}

void Variable::print(int level) const {
    indent(level);
    printf("Variable %s\n", name.c_str());
}

void Assignment::print(int level) const {
    indent(level);
    printf("Assignment %s\n", to_text(op));
    target->print(level + 1);
    value->print(level + 1);
}

void Unary::print(int level) const {
    indent(level);
    printf("Unary %s\n", to_text(op));
    operand->print(level + 1);
}

void Binary::print(int level) const {
    indent(level);
    printf("Binary %s\n", to_text(op));
    left->print(level + 1);
    right->print(level + 1);
}

void Ternary::print(int level) const {
    indent(level);
    printf("Ternary\n");
    condition->print(level + 1);
    true_value->print(level + 1);
    false_value->print(level + 1);
}

void VarDeclaration::print(int level) const {
    indent(level);
    printf("VarDeclaration %s %s %s\n", name.c_str(), to_text(scope), is_constant ? "constant" : "");
    type->print(level + 1);
    if(init_value != nullptr) {
        init_value->print(level + 1);
    }
}

void BasicType::print(int level) const {
    indent(level);
    printf("BasicType %s\n", to_text(type));
}

void Program::print(int level) const {
    indent(level);
    printf("Program\n");
    for(Statement *stmt: statements) {
        stmt->print(level + 1);
    }
}

void IncrementDecrement::print(int level) const {
    indent(level);
    printf("IncrementDecrement %s %s\n", is_increment ? "++" : "--", is_prefix ? "prefix" : "postfix");
    operand->print(level + 1);
}

void Indexing::print(int level) const {
    indent(level);
    printf("Indexing\n");
    structure->print(level + 1);
    index->print(level + 1);
}

void Conversion::print(int level) const {
    indent(level);
    printf("Conversion\n");
    expr->print(level + 1);
    new_type->print(level + 1);
}

void Call::print(int level) const {
    indent(level);
    printf("Call %s\n", name.c_str());
    for(Expression *expr : args) {
        expr->print(level + 1);
    }
}

void Allocate::print(int level) const {
    indent(level);
    printf("Allocate\n");
    type->print(level + 1);
    if(num_elements != nullptr) {
        num_elements->print(level + 1);
    }
}

void TableLiteral::print(int level) const {
    indent(level);
    printf("TableLiteral\n");
    for(Expression *expr : elements) {
        expr->print(level + 1);
    }
}

void TupleLiteral::print(int level) const {
    indent(level);
    printf("TupleLiteral\n");
    for(Expression *expr : elements) {
        expr->print(level + 1);
    }
}

void TupleType::print(int level) const {
    indent(level);
    printf("TupleType\n");
    item_type->print(level + 1);
}

void TableType::print(int level) const {
    indent(level);
    printf("TableType\n");
    if(size != nullptr) {
        size->print(level + 1);
    }
    item_type->print(level + 1);
}

void PointerType::print(int level) const {
    indent(level);
    printf("PointerType %s\n", is_constant ? "constant" : "");
    target_type->print(level + 1);
}

void Break::print(int level) const {
    indent(level);
    printf("Break\n");
}

void Goto::print(int level) const {
    indent(level);
    printf("Goto %s\n", label.c_str());
}

void Label::print(int level) const {
    indent(level);
    printf("Label %s %s\n", name.c_str(), is_declaration ? "declaration" : "");
}

void LabelDeclaration::print(int level) const {
    indent(level);
    printf("LabelDeclaration ");
    for(std::string lbl : labels) {
        printf("%s ", lbl.c_str());
    }
    printf("\n");
}

void StatementExpr::print(int level) const {
    indent(level);
    printf("StatementExpr\n");
    expr->print(level + 1);
}

void Deallocate::print(int level) const {
    indent(level);
    printf("Deallocate\n");
    expr->print(level + 1);
}

void Return::print(int level) const {
    indent(level);
    printf("Return\n");
    if(value != nullptr) {
        value->print(level + 1);
    }
}

void While::print(int level) const {
    indent(level);
    printf("While\n");

    cond->print(level + 1);

    print_body("body", body, level + 1);
}

void For::print(int level) const {
    indent(level);
    printf("For %s %s\n", var.c_str(), end_included ? "End included" : "");
    var_type->print(level + 1);
    start->print(level + 1);
    end->print(level + 1);

    print_body("body", body, level + 1);
}

void If::print(int level) const {
    indent(level);
    printf("If\n");
    cond->print(level + 1);

    print_body("then", body, level + 1);

    for(ElseIf block : elseif_blocks) {
        block.print(level + 1);
    }

    print_body("else", else_body, level + 1);
}

void ElseIf::print(int level) const {
    indent(level);
    printf("ElseIf\n");
    cond->print(level + 1);

    print_body("then", body, level + 1);
}

void Parameter::print(int level) const {
    indent(level);
    printf("Parameter %s %s\n", name.c_str(), is_constant ? "constant" : "");
    type->print(level + 1);
}

void Subprogram::print(int level) const {
    indent(level);
    printf("Subprogram %s\n", name.c_str());

    for(Parameter *param: params) {
        param->print(level + 1);
    }
    if(return_type != nullptr) {
        return_type->print(level + 1);
    }

    print_body("body", body, level + 1);
}