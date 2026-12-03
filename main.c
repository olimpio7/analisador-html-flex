#include "analisador.h"

int main(int argc, char **argv) {
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            perror("Erro ao abrir arquivo");
            return 1;
        }
    } else {
        yyin = stdin;
    }

    yylex();
    imprimir_estatisticas();

    if (argc > 1) {
        fclose(yyin);
    }
    return 0;
}