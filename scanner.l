%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

static int total_linhas = 0;
static int nivel = 0;

static void contar_quebras(const char *s) {
    for (int i = 0; s[i] != '\0'; i++) {
        if (s[i] == '\n') {
            total_linhas++;
        }
    }
}

static void imprimir_indentacao(int n) {
    for (int i = 0; i < n; i++) {
        printf("  ");
    }
}

static int eh_tag_vazia(const char *tag) {
    int len = (int)strlen(tag);
    if (len >= 2 && tag[len - 2] == '/' && tag[len - 1] == '>') {
        return 1;
    }

    char nome[32];
    int i = 1; /* pula '<' */
    int j = 0;
    while (tag[i] != '\0' && (isalnum((unsigned char)tag[i]) || tag[i] == '-') && j < 31) {
        nome[j++] = (char)tolower((unsigned char)tag[i++]);
    }
    nome[j] = '\0';

    const char *vazias[] = {
        "br", "img", "meta", "link", "hr", "input",
        "source", "area", "base", "col", "embed", "param", "track", "wbr"
    };
    int total = (int)(sizeof(vazias) / sizeof(vazias[0]));
    for (int k = 0; k < total; k++) {
        if (strcmp(nome, vazias[k]) == 0) {
            return 1;
        }
    }
    return 0;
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
        imprimir_indentacao(nivel);
        printf("%.*s\n", len, texto);
    }
}
%}

%option noyywrap
%option noinput nounput
%x COMMENT

%%

"<!--"                          { BEGIN(COMMENT); }
<COMMENT>"-->"                  { BEGIN(INITIAL); }
<COMMENT>\n                     { total_linhas++; }
<COMMENT>.                      { /* ignora o conteudo do comentario */ }

"<!"[dD][oO][cC][tT][yY][pP][eE][^>]*">" {
                                  contar_quebras(yytext);
                                  imprimir_indentacao(nivel);
                                  printf("%s\n", yytext);
                                }

"</"[a-zA-Z][a-zA-Z0-9-]*[ \t\r\n]*">" {
                                  contar_quebras(yytext);
                                  if (nivel > 0) {
                                      nivel--;
                                  }
                                  imprimir_indentacao(nivel);
                                  printf("%s\n", yytext);
                                }

"<"[a-zA-Z][a-zA-Z0-9-]*[^>]*">" {
                                  contar_quebras(yytext);
                                  imprimir_indentacao(nivel);
                                  printf("%s\n", yytext);
                                  if (!eh_tag_vazia(yytext)) {
                                      nivel++;
                                  }
                                }

[^<\n]+                         { imprimir_texto(yytext); }
\n                              { total_linhas++; }
.                               { /* ignora caractere isolado */ }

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