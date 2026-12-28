#include <cstdio>
#include <cstring>
#include <cstdlib>
#include "parser.hpp"

constexpr int SYNTAX_ERROR = 1;
constexpr int OUT_OF_MEMORY_ERROR = 2;
constexpr int MISSING_FILE_PATH_ERROR = 3;
constexpr int FILE_NOT_FOUND_ERROR = 4;
constexpr int LEXICAL_ERROR = 5;
constexpr int UNKNOWN_FLAG_ERROR = 6;
constexpr int FILE_EXTENSION_ERROR = 7;

constexpr int NUM_ARGS = 2;

constexpr const char *PRINT_TOKENS_FLAG = "--tokens";
constexpr const char *PRINT_AST_FLAG = "--ast";
constexpr const char *FILE_EXTENSION = ".ql";

extern FILE *yyin;
extern int scanner_errors;
extern bool print_tokens;

int main(int argc, char **argv) {
    if(argc < NUM_ARGS) {
        fprintf(stderr, "Usage: %s <file_name> [--tokens] [--ast]\n", argv[0]);
        return MISSING_FILE_PATH_ERROR;
    }

    const char *file_path = argv[1];
    const char *extension = strrchr(file_path, '.');
    if(extension == nullptr || strcmp(extension, FILE_EXTENSION) != 0) {
        fprintf(stderr, "Invalid file extension: %s (expected %s)\n", file_path, FILE_EXTENSION);
        return FILE_EXTENSION_ERROR;
    }

    bool print_ast = false;

    int idx = NUM_ARGS;
    while(idx < argc) {
        if(strcmp(argv[idx], PRINT_TOKENS_FLAG) == 0) {
            print_tokens = true;
        } else if(strcmp(argv[idx], PRINT_AST_FLAG) == 0) {
            print_ast = true;
        } else {
            fprintf(stderr, "Unknown flag: %s\n", argv[idx]);
            return UNKNOWN_FLAG_ERROR;
        }
        idx++;
    }

    yyin = fopen(file_path, "r");
    if(yyin == nullptr) {
        perror(file_path);
        return FILE_NOT_FOUND_ERROR;
    }

    const int parse_result = yyparse();

    fclose(yyin);

    if(scanner_errors > 0) {
        fprintf(stderr, "%d lexical errors found\n", scanner_errors);
    }

    if(syntax_errors > 0) {
        fprintf(stderr, "%d syntax errors found\n", syntax_errors);
    }

    if(parse_result == OUT_OF_MEMORY_ERROR) {
        fprintf(stderr, "Parser ran out of memory while trying to analyze the program.\n");
        return OUT_OF_MEMORY_ERROR;
    }

    if(scanner_errors > 0) {
        return LEXICAL_ERROR;
    }

    if(syntax_errors > 0) {
        return SYNTAX_ERROR;
    }

    if(print_ast) {
        root->print(0);
    }

    return EXIT_SUCCESS;
}