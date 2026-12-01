%{
#include <stdio.h>
#include <stdlib.h>
%}

%option noyywrap
%x COMMENT

%%

"<!--"                  { BEGIN(COMMENT); }
<COMMENT>"-->"          { BEGIN(INITIAL); printf("[COMENTARIO]\n"); }
<COMMENT>.|\n           { /* ignora o conteudo do comentario */ }

"<!DOCTYPE"[^>]*">"     { printf("[DOCTYPE] %s\n", yytext); }

"</"[a-zA-Z0-9]+">"     { printf("[FECHA]   %s\n", yytext); }

"<"[a-zA-Z0-9]+[^>]*">" { printf("[ABRE]    %s\n", yytext); }

\n                      { /* vamos contar linhas depois */ }
.                       { /* vamos capturar o texto depois */ }

%%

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

    if (argc > 1) {
        fclose(yyin);
    }
    return 0;
}
