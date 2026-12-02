%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int total_linhas = 0;

static void contar_quebras(const char *s) {
    for (int i = 0; s[i] != '\0'; i++) {
        if (s[i] == '\n') {
            total_linhas++;
        }
    }
}

static void imprimir_texto(const char *texto) {
    while (*texto == ' ' || *texto == '\t' || *texto == '\r') {
        texto++;
    }
    int len = (int)strlen(texto);
    while (len > 0 && (texto[len - 1] == ' ' || texto[len - 1] == '\t' || texto[len - 1] == '\r')) {
        len--;
    }
    if (len > 0) {
        printf("[TEXTO]   %.*s\n", len, texto);
    }
}
%}

%option noyywrap
%option noinput nounput
%x COMMENT

%%

"<!--"                  { BEGIN(COMMENT); }
<COMMENT>"-->"          { BEGIN(INITIAL); printf("[COMENTARIO]\n"); }
<COMMENT>\n             { total_linhas++; }
<COMMENT>.              { /* ignora o conteudo do comentario */ }

"<!DOCTYPE"[^>]*">"     { contar_quebras(yytext); printf("[DOCTYPE] %s\n", yytext); }

"</"[a-zA-Z0-9]+">"     { printf("[FECHA]   %s\n", yytext); }

"<"[a-zA-Z0-9]+[^>]*">" { contar_quebras(yytext); printf("[ABRE]    %s\n", yytext); }

[^<\n]+                 { imprimir_texto(yytext); }
\n                      { total_linhas++; }
.                       { /* ignora caractere isolado */ }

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
    printf("\nQuantidade de linhas: %d;\n", total_linhas);

    if (argc > 1) {
        fclose(yyin);
    }
    return 0;
}