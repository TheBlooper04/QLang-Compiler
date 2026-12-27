#include <cstdio>
#include <cstring>
#include "parser.hpp"

constexpr int MISSING_FILE_PATH_ERROR = 3;
constexpr int FILE_NOT_FOUND_ERROR = 4;
constexpr int LEXICAL_ERROR = 5;

constexpr int NUM_ARGS = 2;

constexpr const char *PRINT_TOKENS_FLAG = "--tokens";
constexpr const char *PRINT_AST_FLAG = "--ast";

extern FILE *yyin;
extern int scanner_errors;
int main(int argc, char **argv) {
    if(argc < NUM_ARGS) {
        fprintf(stderr, "Usage: %s <file_name> [--ast]\n", argv[0]);
        return MISSING_FILE_PATH_ERROR;
    }

    const bool print_ast = argc > NUM_ARGS && strcmp(argv[2], PRINT_AST_FLAG) == 0;

    const char *file_path = argv[1];
    yyin = fopen(file_path, "r");
    if(yyin == nullptr) {
        perror(file_path);
        return FILE_NOT_FOUND_ERROR;
    }

    const int exit_code = yyparse();

    fclose(yyin);

    if(scanner_errors > 0) {
        fprintf(stderr, "Lexical errors detected: %d\n", scanner_errors);
        return LEXICAL_ERROR;
    }

    if(exit_code == 0 and print_ast) {
        root->print(0);
    }

    return exit_code;
}