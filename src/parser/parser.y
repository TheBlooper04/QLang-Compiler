%{
    #include <cstdio>
    int yylex();
    void yyerror(const char *message);
    extern int yylineno;
%}

%code requires 
{
  #include "ast/ast.hpp"
}

%code provides
{
 extern Program *root;
}

%define parse.error verbose
%locations
%start program

%union {
    std::string *text;
    Type *type;
    Statement* statement;
    Expression *expr;
    Parameter* param;
    VarDeclaration *declaration;
    ElseIf *elseif_block;
    std::vector<Statement*> *stmts;
    std::vector<Expression*> *exprs;
    std::vector<Parameter*> *params;
    std::vector<VarDeclaration*> *var_declrs;
    std::vector<ElseIf> *elseif_blocks;
    std::vector<std::string> *ids;
    ScopeType scope;
    UnaryOP uop;
    AssignOP aop;
    bool flag;
}

%token KW_DEFINE
%token KW_DECLARE
%token KW_FUNCTION
%token KW_PROCEDURE
%token KW_LABEL
%token KW_CONST
%token KW_GLOBAL
%token KW_INHERITED

%token KW_CALL
%token KW_WITH
%token KW_ARGS
%token KW_RETURN
%token KW_EARLY

%token KW_IF
%token KW_THEN
%token KW_ELSE
%token KW_ELSEIF
%token KW_WHILE
%token KW_FOR
%token KW_IN
%token KW_RANGE
%token KW_LOOP
%token KW_BREAK
%token KW_GOTO
%token KW_PASS
%token KW_END

%token KW_AND
%token KW_OR
%token KW_NOT
%token KW_XOR
%token KW_MOD
%token KW_AS

%token KW_ALLOCATE
%token KW_DEALLOCATE

%token KW_TRUE
%token KW_FALSE
%token KW_NULL

%token KW_CHAR
%token KW_INT
%token KW_LONG
%token KW_FLOAT
%token KW_DOUBLE
%token KW_BOOL
%token KW_STR
%token KW_TUPLE
%token KW_TABLE
%token KW_POINTER

%token PLUS_OP
%token MINUS_OP
%token MULT_OP
%token DIV_OP
%token INT_DIV_OP
%token INC_OP
%token DECR_OP

%token EQ_OP
%token NE_OP
%token LT_OP
%token LE_OP
%token GT_OP
%token GE_OP

%token ASSIGN_OP
%token ADD_ASSIGN_OP
%token SUB_ASSIGN_OP
%token MULT_ASSIGN_OP
%token DIV_ASSIGN_OP
%token INT_DIV_ASSIGN_OP
%token MOD_ASSIGN_OP

%token ADDRESS_OP
%token DEREF_OP

%token QMARK
%token LPAREN
%token RPAREN
%token LBRACKET
%token RBRACKET
%token SEMICOLON
%token COLON
%token COMMA
%token DOTDOT

%token <text> ID INT_LIT REAL_LIT STR_LIT CHAR_LIT

%type <stmts> top_level_list top_level_item var_statement var_form multi_var_declaration stmt_item body statements grouped_declaration else_block qualifiers only_scope multiple_qualifiers
%type <exprs> item_list tuple_elements args with_args
%type <statement> for_loop while_loop loop conditional jump return deallocate simple_stmt break label put_label function procedure subprogram
%type <expr> literal constant_literals var parenthesis basic_expr bin_expr expr table_lit tuple_lit num_elements return_value memory_alloc call assignment ternary conversion pre_expr post_expr logical_neg incr_decr table_dimension
%type <declaration> var_declaration var_definition scope_var_item multipleq_var_item
%type <scope> scope_qualifier scope_type
%type <type> var_type basic_data_type plain_type
%type <elseif_block> cond_struct
%type <elseif_blocks> chained_structures
%type <flag> end_range operand type_qualifier
%type <ids> id_list
%type <param> param_item
%type <params> params param_list
%type <var_declrs> scope_var_list multipleq_var_list
%type <uop> pre_op_types sign pointer_ops
%type <aop> assign_op_type basic compound

%right ASSIGN_OP ADD_ASSIGN_OP SUB_ASSIGN_OP MULT_ASSIGN_OP DIV_ASSIGN_OP INT_DIV_ASSIGN_OP MOD_ASSIGN_OP
%right QMARK COLON
%left KW_OR
%left KW_XOR
%left KW_AND
%precedence KW_NOT
%left EQ_OP NE_OP
%left LT_OP LE_OP GT_OP GE_OP
%left PLUS_OP MINUS_OP
%left MULT_OP DIV_OP INT_DIV_OP KW_MOD
%precedence KW_AS
%precedence PREFIX
%precedence INC_OP DECR_OP LBRACKET
%%
program : top_level_list 
            {
                root = new Program();
                root->line = @$.first_line;
                root->statements = *$1;
            }
            ;

top_level_list : top_level_list top_level_item  
                {   
                    for(Statement* stmt : *$2) {
                        $1->push_back(stmt);
                    }
                    $$ = $1;
                }
                | %empty
                {$$ = new std::vector<Statement*>();}
                ;
top_level_item : var_statement
                {$$ = $1;}
                | grouped_declaration
                {$$ = $1;}
                | label
                {
                    $$ = new std::vector<Statement*>();
                    $$->push_back($1);
                }
                | subprogram
                {
                    $$ = new std::vector<Statement*>();
                    $$->push_back($1);
                }
                ;

var_statement : var_form SEMICOLON 
                {$$ = $1;}
                ;

var_form : var_declaration
            {
                $$ = new std::vector<Statement*>();
                $$->push_back($1);
            }
            | var_definition
            {
                $$ = new std::vector<Statement*>();
                $$->push_back($1);
            }
            | multi_var_declaration
            {
                $$ = $1;
            }
            ;
var_declaration : ID COLON scope_qualifier type_qualifier var_type 
                {
                    VarDeclaration *vardeclr = new VarDeclaration();
                    vardeclr->line = @$.first_line;
                    vardeclr->name = *$1;
                    vardeclr->scope = $3;
                    vardeclr->is_constant = $4;
                    vardeclr->type = $5;
                    $$ = vardeclr;
                }
                ;
var_definition : var_declaration ASSIGN_OP expr 
                {
                    VarDeclaration *vardeclr = $1;
                    vardeclr->init_value = $3;
                    $$ = vardeclr;
                }
                ;
multi_var_declaration : ID COMMA id_list COLON scope_qualifier type_qualifier var_type 
                        {
                            $$ = new std::vector<Statement*>();
                            
                            VarDeclaration *vardeclr = new VarDeclaration();
                            vardeclr->line = @$.first_line;
                            vardeclr->name = *$1;
                            vardeclr->scope = $5;
                            vardeclr->is_constant = $6;
                            vardeclr->type = $7;

                            $$->push_back(vardeclr);

                            for(std::string id : *$3) {
                                VarDeclaration *var = new VarDeclaration();
                                var->line = @$.first_line;
                                var->name = id;
                                var->scope = $5;
                                var->is_constant = $6;
                                var->type = $7;
                                $$->push_back(var);
                            }    
                        }
                        ;

id_list : id_list COMMA ID 
            {
                $1->push_back(*$3);
                $$ = $1;
            }
            | ID 
            {
                $$ = new std::vector<std::string>();
                $$->push_back(*$1);
            }
            ;

scope_qualifier : KW_GLOBAL 
                {$$ = ScopeType::GLOBAL;}
                | KW_INHERITED 
                {$$ = ScopeType::INHERITED;}
                | %empty 
                {$$ = ScopeType::PRIVATE;}
                ;
type_qualifier : KW_CONST 
                {$$ = true;}
                | %empty 
                {$$ = false;}
                ;

var_type : basic_data_type
            {$$ = $1;}
            | var_type KW_TUPLE
            {
                TupleType *tt = new TupleType();
                tt->line = @$.first_line;
                tt->item_type = $1;
                $$ = tt;
            }
            | var_type KW_TABLE table_dimension
            {
                TableType *tt = new TableType();
                tt->line = @$.first_line;
                tt->item_type = $1;
                tt->size = $3;
                $$ = tt;
            }
            | var_type type_qualifier KW_POINTER
            {               
                PointerType *ptr = new PointerType();
                ptr->line = @$.first_line;
                ptr->target_type = $1;
                ptr->is_constant = $2;
                $$ = ptr;
            }
            ;

basic_data_type : KW_INT 
                {
                    BasicType *bt = new BasicType();
                    bt->line = @$.first_line;
                    bt->type = BasicDataType::INTEGER;
                    $$ = bt;
                }
                | KW_LONG 
                {
                    BasicType *bt = new BasicType();
                    bt->line = @$.first_line;
                    bt->type = BasicDataType::LONG;
                    $$ = bt;
                }
                | KW_CHAR 
                {
                    BasicType *bt = new BasicType();
                    bt->line = @$.first_line;
                    bt->type = BasicDataType::CHAR;
                    $$ = bt;
                }
                | KW_BOOL 
                {
                    BasicType *bt = new BasicType();
                    bt->line = @$.first_line;
                    bt->type = BasicDataType::BOOL;
                    $$ = bt;
                }
                | KW_FLOAT
                {
                    BasicType *bt = new BasicType();
                    bt->line = @$.first_line;
                    bt->type = BasicDataType::FLOAT;
                    $$ = bt;
                }
                | KW_DOUBLE 
                {
                    BasicType *bt = new BasicType();
                    bt->line = @$.first_line;
                    bt->type = BasicDataType::DOUBLE;
                    $$ = bt;
                }
                | KW_STR
                {
                    BasicType *bt = new BasicType();
                    bt->line = @$.first_line;
                    bt->type = BasicDataType::STRING;
                    $$ = bt;
                }
                ;

table_dimension : LBRACKET expr RBRACKET 
                    {$$ = $2;}
                    | %empty %prec PREFIX
                    {$$ = nullptr;}
                    ;
plain_type : basic_data_type
                {$$ = $1;}
            | var_type type_qualifier KW_POINTER
                {
                    PointerType *ptr = new PointerType();
                    ptr->line = @$.first_line;
                    ptr->target_type = $1;
                    ptr->is_constant = $2;
                    $$ = ptr;
                }
            ;
grouped_declaration : KW_DECLARE qualifiers SEMICOLON 
                        {$$ = $2;}
                        ;
qualifiers : only_scope 
            {$$ = $1;}
            | multiple_qualifiers 
            {$$ = $1;}
            ;
only_scope : scope_type LPAREN scope_var_list RPAREN 
            {
                $$ = new std::vector<Statement*>();
                for(VarDeclaration *vardeclr : *$3) {
                    vardeclr->scope = $1;
                    $$->push_back(vardeclr);
                }
            }
            ;
scope_type : KW_GLOBAL 
            {$$ = ScopeType::GLOBAL;}
            | KW_INHERITED 
            {$$ = ScopeType::INHERITED;}
            ;

scope_var_list : scope_var_list scope_var_item 
                {
                    $1->push_back($2);
                    $$ = $1;
                }
                | scope_var_item
                {
                    $$ = new std::vector<VarDeclaration*>();
                    $$->push_back($1);
                }
                ;
scope_var_item : ID COLON var_type ASSIGN_OP expr SEMICOLON 
                {
                    VarDeclaration *vardeclr = new VarDeclaration();
                    vardeclr->line = @$.first_line;
                    vardeclr->name = *$1;
                    vardeclr->type = $3;
                    vardeclr->init_value = $5;
                    $$ = vardeclr;
                }
                ;
multiple_qualifiers : scope_qualifier type_qualifier var_type LPAREN multipleq_var_list RPAREN 
                    {
                        $$ = new std::vector<Statement*>();
                        for(VarDeclaration *vardeclr : *$5) {
                            vardeclr->scope = $1;
                            vardeclr->is_constant = $2;
                            vardeclr->type = $3;
                            $$->push_back(vardeclr);
                        }
                    }
                    ;

multipleq_var_list : multipleq_var_list multipleq_var_item
                    {
                        $1->push_back($2);
                        $$ = $1;
                    }
                    | multipleq_var_item
                    {
                        $$ = new std::vector<VarDeclaration*>();
                        $$->push_back($1);
                    }
                    ;
multipleq_var_item : ID ASSIGN_OP expr SEMICOLON 
        {
            VarDeclaration *vardeclr = new VarDeclaration();
            vardeclr->line = @$.first_line;
            vardeclr->name= *$1;
            vardeclr->init_value = $3;
            $$ = vardeclr;
        }
    ;

label : KW_DEFINE KW_LABEL id_list SEMICOLON 
            {
                LabelDeclaration *l = new LabelDeclaration();
                l->line = @$.first_line;
                l->labels = *$3;
                $$ = l;
            }
            ;

put_label : KW_DEFINE KW_LABEL ID COLON
                {
                    Label *lbl = new Label();
                    lbl->line = @$.first_line;
                    lbl->name = *$3;
                    lbl->is_declaration = true;
                    $$ = lbl;
                }
            | ID COLON
                {
                    Label *lbl = new Label();
                    lbl->line = @$.first_line;
                    lbl-> name = *$1;
                    lbl->is_declaration = false;
                    $$ = lbl;
                }
            ;
subprogram : function
                {$$ = $1;}
            | procedure 
                {$$ = $1;}
            ;
                

function :  KW_DEFINE KW_FUNCTION ID LPAREN params RPAREN COLON var_type
                body
            KW_END KW_FUNCTION SEMICOLON
            {
                Subprogram *func = new Subprogram();
                func->line = @$.first_line;
                func->name = *$3;
                func->params = *$5;
                func->return_type = $8;
                func->body = *$9;
                $$ = func;
            }
            ;
procedure : KW_DEFINE KW_PROCEDURE ID LPAREN params RPAREN COLON
                body
            KW_END KW_PROCEDURE SEMICOLON
            {
                Subprogram *proc = new Subprogram();
                proc->line = @$.first_line;
                proc->name = *$3;
                proc->params = *$5;
                proc->return_type = nullptr;
                proc-> body = *$8;
                $$ = proc;
            }
            ;
params : param_list 
            {$$ = $1;}
        | %empty 
            {$$ = new std::vector<Parameter*>();}
        ;
            
param_list : param_list COMMA param_item
                {
                    $1->push_back($3);
                    $$ = $1;
                }
            | param_item
                {
                    $$ = new std::vector<Parameter*>();
                    $$->push_back($1);
                }
            ;
param_item : ID COLON type_qualifier var_type 
                {
                    Parameter *param = new Parameter();
                    param->line = @$.first_line;
                    param->name = *$1;
                    param->type = $4;
                    param->is_constant = $3;
                    $$= param;
                }
            ;
body : statements
        {$$ = $1;}
        | KW_PASS SEMICOLON
        {$$ = new std::vector<Statement*>();}
        ;
statements : statements stmt_item 
                {
                    for (Statement *stmt : *$2) {
                        $1->push_back(stmt);
                    }
                    $$ = $1;
                }
                | stmt_item
                {
                    $$ = $1;
                }
                ;
stmt_item : simple_stmt SEMICOLON
                {
                    $$ = new std::vector<Statement*>();
                    $$->push_back($1);
                }
            | var_statement
                {$$ = $1;}
            | grouped_declaration
                {$$ = $1;}
            | put_label
                {
                    $$ = new std::vector<Statement*>();
                    $$->push_back($1);
                }
            | conditional
                {
                    $$ = new std::vector<Statement*>();
                    $$->push_back($1);
                }
            | loop
                {
                    $$ = new std::vector<Statement*>();
                    $$->push_back($1);
                }
            ;
simple_stmt : assignment
                {
                    StatementExpr *exprstmt = new StatementExpr();
                    exprstmt->line = @$.first_line;
                    exprstmt->expr = $1;
                    $$= exprstmt;
                }
                | incr_decr
                {
                    StatementExpr *exprstmt = new StatementExpr();
                    exprstmt->line = @$.first_line;
                    exprstmt->expr = $1;
                    $$= exprstmt;
                }
                | call
                {
                    StatementExpr *exprstmt = new StatementExpr();
                    exprstmt->line = @$.first_line;
                    exprstmt->expr = $1;
                    $$= exprstmt;
                }
                | deallocate
                {$$ = $1;}
                | break
                {$$ = $1;}
                | return
                {$$ = $1;}
                | jump
                {$$ = $1;}
                ;
deallocate : KW_DEALLOCATE expr 
            {
                Deallocate *dealloc = new Deallocate();
                dealloc->line = @$.first_line;
                dealloc->expr = $2;
                $$ = dealloc;
            }
            ;
break : KW_BREAK 
        {
            Break *br = new Break();
            br->line = @$.first_line;
            $$ = br;
        }    
        ;
return : KW_RETURN return_value 
        {
            Return *rtn = new Return();
            rtn->line = @$.first_line;
            rtn->value = $2;
            $$ = rtn;
        }
        ;
return_value : KW_EARLY 
                {$$ = nullptr;}
                | expr 
                {$$ = $1;}
                ; 
jump : KW_GOTO ID 
        {
            Goto *gt = new Goto();
            gt->line = @$.first_line;
            gt->label = *$2;
            $$ = gt;
        }
        ;

conditional :   KW_IF expr KW_THEN
                    body
                chained_structures
                else_block
                KW_END KW_IF SEMICOLON
                {
                    If *if_cond = new If();
                    if_cond->line = @$.first_line;
                    if_cond->cond = $2;
                    if_cond->body = *$4;
                    if_cond->elseif_blocks = *$5;
                    if_cond->else_body = *$6;
                    $$ = if_cond;
                }
                ;
chained_structures : chained_structures cond_struct 
                        {
                            $1->push_back(*$2);
                            $$ = $1;
                        }                        
                    | %empty
                        {$$ = new std::vector<ElseIf>();}
                    ;
cond_struct : KW_ELSEIF expr KW_THEN
                body
                {
                    ElseIf *elseif_block = new ElseIf();
                    elseif_block->line = @$.first_line;
                    elseif_block->cond = $2;
                    elseif_block->body = *$4;
                    $$ = elseif_block;
                }
                ;
else_block : KW_ELSE body
            {$$= $2;}    
            | %empty
            {$$ = new std::vector<Statement*>();}
            ;
loop : while_loop 
        {$$ = $1;}
        | for_loop 
        {$$ = $1;}
        ;

while_loop :    KW_WHILE expr KW_LOOP
                    body
                KW_END KW_LOOP SEMICOLON
                {
                    While *wloop = new While();
                    wloop->line = @$.first_line;
                    wloop->cond = $2;
                    wloop->body = *$4;
                    $$ = wloop;
                }
                ;
for_loop :  KW_FOR ID KW_IN var_type KW_RANGE LBRACKET expr DOTDOT expr end_range KW_LOOP
                body
            KW_END KW_LOOP SEMICOLON
            {
                For *floop = new For();
                floop->line = @$.first_line;
                floop->var = *$2;
                floop->var_type = $4;
                floop->start = $7;
                floop->end = $9;
                floop->end_included = $10;
                floop->body = *$12;
                $$ = floop;
            }
            ;
            
end_range : RBRACKET
                {$$ = true;}
            | RPAREN 
                {$$ = false;}
            ;

expr : basic_expr
            {$$ = $1;}
        | bin_expr
            {$$ = $1;}
        | pre_expr
            {$$ = $1;}
        | post_expr
            {$$ = $1;}
        | assignment
            {$$ = $1;}
        | conversion
            {$$ = $1;}
        | ternary
            {$$ = $1;}
        | call
            {$$ = $1;}
        | memory_alloc
            {$$ = $1;}
        | tuple_lit
            {$$ = $1;}
        | table_lit
            {$$ = $1;}
        | incr_decr
            {$$ = $1;}
        | logical_neg
            {$$ = $1;}
        ;
basic_expr : literal 
            {$$ = $1;}
        | constant_literals 
            {$$ = $1;}
        | var 
            {$$ = $1;}
        | parenthesis 
            {$$ = $1;}
        ;
literal : INT_LIT 
            {
                Literal *lit = new Literal();
                lit->line = @$.first_line;
                lit->type = LiteralType::INTEGER;
                lit->value = *$1;
                $$ = lit;
            }
            | REAL_LIT 
            {
                Literal *lit = new Literal();
                lit->line = @$.first_line;
                lit->type = LiteralType::FLOAT;
                lit->value = *$1;
                $$ = lit;
            }
            | STR_LIT 
            {
                Literal *lit = new Literal();
                lit->line = @$.first_line;
                lit->type = LiteralType::STRING;
                lit->value = *$1;
                $$ = lit;
            }
            | CHAR_LIT
            {
                Literal *lit = new Literal();
                lit->line = @$.first_line;
                lit->type = LiteralType::CHAR;
                lit->value = *$1;
                $$ = lit;
            }
            ;
constant_literals : KW_TRUE 
                    {
                        Literal *lit = new Literal();
                        lit->line = @$.first_line;
                        lit->type = LiteralType::BOOL;
                        lit->value = "True";
                        $$ = lit;
                    }
            | KW_FALSE 
                    {
                        Literal *lit = new Literal();
                        lit->line = @$.first_line;
                        lit->type = LiteralType::BOOL;
                        lit->value = "False";
                        $$ = lit;
                    }
            
            | KW_NULL 
                    {
                        Literal *lit = new Literal();
                        lit->line = @$.first_line;
                        lit->type = LiteralType::NULL_VALUE;
                        lit->value = "null";
                        $$ = lit;
                    }
            ;
var : ID
    {
        Variable *var = new Variable();
        var->line = @$.first_line;
        var->name = *$1;
        $$ = var;
    }
    ;
parenthesis : LPAREN expr RPAREN 
            {$$ = $2;}
            ;

bin_expr : expr PLUS_OP expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::PLUS;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr MINUS_OP expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::MINUS;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr MULT_OP expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::MULT;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr DIV_OP expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::DIV;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr INT_DIV_OP expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::INTEGER_DIV;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr KW_MOD expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::MOD;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr EQ_OP expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::EQ;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr NE_OP expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::NE;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr LT_OP expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::LT;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr LE_OP expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::LE;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr GT_OP expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::GT;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr GE_OP expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::GE;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr KW_AND expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::AND;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr KW_OR expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::OR;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            | expr KW_XOR expr
            {
                Binary *b = new Binary();
                b->line = @$.first_line;
                b->op = BinaryOP::XOR;
                b->left = $1;
                b->right = $3;
                $$ = b;
            }
            ;
pre_expr : pre_op_types expr %prec PREFIX 
            {
                Unary *u = new Unary();
                u->line = @$.first_line;
                u->op = $1;
                u->operand = $2;
                $$ = u;
            }
            ;
logical_neg : KW_NOT expr 
            {
                Unary *u = new Unary();
                u->line = @$.first_line;
                u->op = UnaryOP::NOT;
                u->operand = $2;
                $$ = u;
            }
            ;
pre_op_types : sign 
            {$$ = $1;}
            | pointer_ops 
            {$$ = $1;}
            ;
sign : MINUS_OP 
        {$$ = UnaryOP::MINUS;}
        | PLUS_OP 
        {$$ = UnaryOP::PLUS;}
        ;
pointer_ops : DEREF_OP 
                {$$ = UnaryOP::DEREFERENCE;}
            | ADDRESS_OP 
                {$$ = UnaryOP::ADDRESSOF;}
            ;
incr_decr : operand expr %prec PREFIX
            {
                IncrementDecrement *incdecr = new IncrementDecrement();
                incdecr->line = @$.first_line;
                incdecr->is_increment = $1;
                incdecr->is_prefix = true;
                incdecr->operand = $2;
                $$ = incdecr;
            }
            | expr operand
            {
                IncrementDecrement *incdecr = new IncrementDecrement();
                incdecr->line = @$.first_line;
                incdecr->is_increment = $2;
                incdecr->is_prefix = false;
                incdecr->operand = $1;
                $$ = incdecr;
            }
            ;
operand : INC_OP 
            {$$ = true;}
        | DECR_OP 
            {$$ = false;}
        ;
post_expr : expr LBRACKET expr RBRACKET 
            {
                Indexing *indx = new Indexing();
                indx->line = @$.first_line;
                indx->structure = $1;
                indx->index = $3;
                $$ = indx;
            }
        ;

conversion : expr KW_AS plain_type 
            {
                Conversion *c = new Conversion();
                c->line = @$.first_line;
                c->expr = $1;
                c->new_type = $3;
                $$= c;
            }
            ;

ternary : expr QMARK expr COLON expr 
            {
                Ternary *t = new Ternary();
                t->line = @$.first_line;
                t->condition = $1;
                t->true_value = $3;
                t->false_value = $5;
                $$= t;
            }
            ;

assignment : expr assign_op_type expr %prec ASSIGN_OP 
            {
                Assignment *a = new Assignment();
                a->line = @$.first_line;
                a->target = $1;
                a->op = $2;
                a->value = $3;
                $$ = a;
            }
            ;
assign_op_type : basic 
                    { $$ = $1;}
                | compound
                    {$$ = $1;}
                ;
basic : ASSIGN_OP 
        {$$ = AssignOP::ASSIGN;}
        ;

compound : ADD_ASSIGN_OP 
            {$$ = AssignOP::ADD_ASSIGN;}
            | SUB_ASSIGN_OP 
                {$$ = AssignOP::SUB_ASSIGN;}
            | MULT_ASSIGN_OP
                {$$ = AssignOP::MULT_ASSIGN;}
            | DIV_ASSIGN_OP 
                {$$ = AssignOP::DIV_ASSIGN;}
            | INT_DIV_ASSIGN_OP 
                {$$ = AssignOP::INTEGER_DIV_ASSIGN;}
            | MOD_ASSIGN_OP
                {$$ = AssignOP::MOD_ASSIGN;}
            ;
call : KW_CALL ID with_args 
        {
            Call *c = new Call();
            c->line = @$.first_line;
            c->name = *$2;
            c->args = *$3;
            $$ = c;
        }
        ;

with_args : KW_WITH KW_ARGS LPAREN args RPAREN
                {
                    $$ = $4;
                }
            | %empty
                {
                    $$ = new std::vector<Expression*>();
                }
            ;
args : args COMMA expr
        {
            $1->push_back($3);
            $$ = $1;
        }
        | expr
        {
            $$= new std::vector<Expression*>();
            $$->push_back($1);
        }
        ;
memory_alloc : KW_ALLOCATE plain_type num_elements 
                {
                    Allocate *a = new Allocate();
                    a->line = @$.first_line;
                    a->type = $2;
                    a->num_elements = $3;
                    $$ = a;
                }
                ;



num_elements : LBRACKET expr RBRACKET
                {
                    $$ = $2;
                }
                | %empty %prec PREFIX
                {
                    $$ = nullptr;
                }
                ;

tuple_lit : LPAREN tuple_elements RPAREN 
            {
                TupleLiteral *t = new TupleLiteral();
                t->line = @$.first_line;
                t->elements = *$2;
                $$ = t;
            };


tuple_elements : %empty
                {$$= new std::vector<Expression*>();}
                | expr COMMA
                {   
                    $$= new std::vector<Expression*>();
                    $$->push_back($1);
                }
                | expr COMMA item_list  
                {
                    $3->insert($3->begin(),$1);
                    $$ = $3;
                }
                ;
table_lit : LBRACKET item_list RBRACKET 
            {
                TableLiteral *t = new TableLiteral();
                t->line = @$.first_line;
                t->elements = *$2;
                $$= t;
            }
            ;
item_list : item_list COMMA expr
            {
                $1 ->push_back($3);
                $$ = $1;
            }
            | expr
            {
                $$ = new std::vector<Expression*>();
                $$ ->push_back($1);
            }
            ;
%%
Program *root = nullptr;
void yyerror(const char *message) {
    fprintf(stderr, "Line %d: %s\n", yylineno, message);
}