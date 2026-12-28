%option noyywrap nounput noinput yylineno
%{
    #include <stdio.h>
    #include "parser.hpp"
    #define YY_USER_ACTION yylloc.first_line = yylloc.last_line = yylineno;
    #define YY_DECL int scan_token()

    int scanner_errors = 0;  
    bool print_tokens = false;
%}

LETTER      [A-Za-z]
DIGIT       [0-9]
BIN_DIGIT   [0-1]
OCT_DIGIT   [0-7]
HEX_DIGIT   [0-9A-F]

ID          ({LETTER}|_)({LETTER}|{DIGIT}|_)*

DECIMAL     0|[1-9]{DIGIT}*
BIN_NUM     "%"{BIN_DIGIT}+
OCT_NUM     "#"{OCT_DIGIT}+
HEX_NUM     "$"{HEX_DIGIT}+

EXPONENT    [Ee][+-]?{DIGIT}+
REAL        {DECIMAL}"."{DIGIT}+{EXPONENT}?

ESCAPED_CHAR    \\[ntr0'"\\]
PLAIN_CHAR      [^'\\\r\n]
CHAR            \'({PLAIN_CHAR}|{ESCAPED_CHAR})\'

STRING          \"([^"\\\r\n]|{ESCAPED_CHAR})*\"

COMMENT         ">>"[^\n]*  

WHITESPACES     [ \n\r\t]+

LEFT_ZEROS      0{DIGIT}+
WRONG_ID_START  {DIGIT}+{ID}
MISMATCH_BASE   [%#$]({LETTER}|{DIGIT}|_)*
WRONG_REAL_NUM  {DIGIT}+"."{DIGIT}+({LETTER}|{DIGIT}|_)*
UNCLOSED_CHAR   \'([^'\\\r\n]|\\[^\r\n])*
INVALID_CHAR    {UNCLOSED_CHAR}\'
UNCLOSED_STR    \"([^"\\\r\n]|\\[^\r\n])*
INVALID_STR     {UNCLOSED_STR}\"
UNKNOWN_SYMBOL   .


%%
"define"        { return KW_DEFINE; }
"declare"       { return KW_DECLARE; }
"function"      { return KW_FUNCTION; }
"procedure"     { return KW_PROCEDURE; }
"label"         { return KW_LABEL; }
"constant"      { return KW_CONST; }
"global"        { return KW_GLOBAL; }
"inherited"     { return KW_INHERITED; }

"call"          { return KW_CALL; }
"with"          { return KW_WITH; }
"args"          { return KW_ARGS; }
"return"        { return KW_RETURN; }
"early"         { return KW_EARLY; }

"if"            { return KW_IF; }
"then"          { return KW_THEN; }
"else"          { return KW_ELSE; }
"elseif"        { return KW_ELSEIF; }
"while"         { return KW_WHILE; }
"for"           { return KW_FOR; }
"in"            { return KW_IN; }
"range"         { return KW_RANGE; }
"loop"          { return KW_LOOP; }
"break"         { return KW_BREAK; }
"goto"          { return KW_GOTO; }
"pass"          { return KW_PASS; }
"end"           { return KW_END; }

"and"           { return KW_AND; }
"or"            { return KW_OR; }
"not"           { return KW_NOT; }
"xor"           { return KW_XOR; }
"mod"           { return KW_MOD; }
"as"            { return KW_AS; }

"allocate"      { return KW_ALLOCATE; }
"deallocate"    { return KW_DEALLOCATE; }   

"True"          { return KW_TRUE; }
"False"         { return KW_FALSE; }
"null"          { return KW_NULL; }  

"character"     { return KW_CHAR; }
"integer"       { return KW_INT; }
"long"          { return KW_LONG; }
"float"         { return KW_FLOAT; }
"double"        { return KW_DOUBLE; }
"boolean"       { return KW_BOOL; }
"string"        { return KW_STR; }
"tuple"         { return KW_TUPLE; }
"table"         { return KW_TABLE; }
"pointer"       { return KW_POINTER; }

"+"             { return PLUS_OP; }
"-"             { return MINUS_OP; }
"*"             { return MULT_OP; }
"/"             { return DIV_OP; }
"//"            { return INT_DIV_OP; }
"++"            { return INC_OP; }
"--"            { return DECR_OP; }

"=="            { return EQ_OP; }
"!="            { return NE_OP; }
"<"             { return LT_OP; }
"<="            { return LE_OP; }
">"             { return GT_OP; }
">="            { return GE_OP; }

"="             { return ASSIGN_OP; }
"+="            { return ADD_ASSIGN_OP; }
"-="            { return SUB_ASSIGN_OP; }
"*="            { return MULT_ASSIGN_OP; }
"/="            { return DIV_ASSIGN_OP; }
"//="           { return INT_DIV_ASSIGN_OP; }
"mod="          { return MOD_ASSIGN_OP; }

"@"             { return ADDRESS_OP; }
"~"             { return DEREF_OP; }

"?"             { return QMARK; }
"("             { return LPAREN; }
")"             { return RPAREN; }
"["             { return LBRACKET; }
"]"             { return RBRACKET; }
";"             { return SEMICOLON; }
":"             { return COLON; }
","             { return COMMA; }
".."            { return DOTDOT; }

{ID}            { yylval.text = new std::string(yytext); return ID; }
{DECIMAL}       { yylval.text = new std::string(yytext); return INT_LIT; }
{BIN_NUM}       { yylval.text = new std::string(yytext); return INT_LIT; }
{OCT_NUM}       { yylval.text = new std::string(yytext); return INT_LIT; }
{HEX_NUM}       { yylval.text = new std::string(yytext); return INT_LIT; }
{REAL}          { yylval.text = new std::string(yytext); return REAL_LIT; }
{CHAR}          { yylval.text = new std::string(yytext); return CHAR_LIT; }
{STRING}        { yylval.text = new std::string(yytext); return STR_LIT; }
{COMMENT}       { /* Ignore all comments */}
{WHITESPACES}   { /* Ignore all whitespaces */}

{LEFT_ZEROS}        { scanner_errors++; fprintf(stderr, "Line %d: number with zeros to the left '%s'\n", yylineno, yytext); }
{WRONG_ID_START}    { scanner_errors++; fprintf(stderr, "Line %d: identifier cannot start with a digit '%s'\n", yylineno, yytext); }
{MISMATCH_BASE}     { scanner_errors++; fprintf(stderr, "Line %d: invalid digits for number base '%s'\n", yylineno, yytext); }
{WRONG_REAL_NUM}    { scanner_errors++; fprintf(stderr, "Line %d: wrong real number provided '%s'\n", yylineno, yytext); }
{UNCLOSED_CHAR}     { scanner_errors++; fprintf(stderr, "Line %d: unclosed char '%s'\n", yylineno, yytext); }
{INVALID_CHAR}      { scanner_errors++; fprintf(stderr, "Line %d: invalid char format provided '%s'\n", yylineno, yytext); }
{UNCLOSED_STR}      { scanner_errors++; fprintf(stderr, "Line %d: unclosed string '%s'\n", yylineno, yytext); }
{INVALID_STR}       { scanner_errors++; fprintf(stderr, "Line %d: invalid string format provided '%s'\n", yylineno, yytext); }
{UNKNOWN_SYMBOL}    { scanner_errors++; fprintf(stderr, "Line %d: unexpected character '%s'\n", yylineno, yytext); }
%%

int yylex() {
    int token = scan_token();
    if(print_tokens && token != YYEOF) {
        printf("%-5d %-20s %s\n", yylineno, token_name(token), yytext);
    }
    return token;
}