%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

static int total_linhas = 0;
static int total_pares_tags = 0;
static int total_caracteres = 0;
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

static void extrair_nome_tag(const char *tag, char *destino, int max_len) {
    int i = 1; /* pula '<' */
    int j = 0;
    while (tag[i] != '\0' && (isalnum((unsigned char)tag[i]) || tag[i] == '-') && j < max_len - 1) {
        destino[j++] = (char)tolower((unsigned char)tag[i++]);
    }
    destino[j] = '\0';
}

static int eh_tag_vazia(const char *tag) {
    int len = (int)strlen(tag);
    if (len >= 2 && tag[len - 2] == '/' && tag[len - 1] == '>') {
        return 1;
    }

    char nome[32];
    extrair_nome_tag(tag, nome, sizeof(nome));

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

static int eh_br_ou_img(const char *tag) {
    char nome[32];
    extrair_nome_tag(tag, nome, sizeof(nome));
    return (strcmp(nome, "br") == 0 || strcmp(nome, "img") == 0);
}

static int contar_chars_utf8(const char *s, int len) {
    int count = 0;
    for (int i = 0; i < len; i++) {
        if (((unsigned char)s[i] & 0xC0) != 0x80) {
            count++;
        }
    }
    return count;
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
        total_caracteres += contar_chars_utf8(texto, len);
    }
}
%}

%option noyywrap
%option noinput nounput
%x COMMENT
%x SCRIPT_TAG
%x STYLE_TAG

%%

"<!--"                          { BEGIN(COMMENT); }
<COMMENT>"-->"                  { BEGIN(INITIAL); }
<COMMENT>\n                     { total_linhas++; }
<COMMENT>.                      { /* ignora o conteudo do comentario */ }

"<"[sS][cC][rR][iI][pP][tT]([ \t\r\n][^>]*)?">" {
                                  contar_quebras(yytext);
                                  imprimir_indentacao(nivel);
                                  printf("%s\n", yytext);
                                  nivel++;
                                  BEGIN(SCRIPT_TAG);
                                }
<SCRIPT_TAG>"</"[sS][cC][rR][iI][pP][tT][ \t\r\n]*">" {
                                  contar_quebras(yytext);
                                  total_pares_tags++;
                                  if (nivel > 0) nivel--;
                                  imprimir_indentacao(nivel);
                                  printf("%s\n", yytext);
                                  BEGIN(INITIAL);
                                }
<SCRIPT_TAG>\n                  { total_linhas++; }
<SCRIPT_TAG>.                   { /* ignora codigo JS na contagem de texto exibido */ }

"<"[sS][tT][yY][lL][eE]([ \t\r\n][^>]*)?">" {
                                  contar_quebras(yytext);
                                  imprimir_indentacao(nivel);
                                  printf("%s\n", yytext);
                                  nivel++;
                                  BEGIN(STYLE_TAG);
                                }
<STYLE_TAG>"</"[sS][tT][yY][lL][eE][ \t\r\n]*">" {
                                  contar_quebras(yytext);
                                  total_pares_tags++;
                                  if (nivel > 0) nivel--;
                                  imprimir_indentacao(nivel);
                                  printf("%s\n", yytext);
                                  BEGIN(INITIAL);
                                }
<STYLE_TAG>\n                   { total_linhas++; }
<STYLE_TAG>.                    { /* ignora codigo CSS na contagem de texto exibido */ }

"<!"[dD][oO][cC][tT][yY][pP][eE][^>]*">" {
                                  contar_quebras(yytext);
                                  imprimir_indentacao(nivel);
                                  printf("%s\n", yytext);
                                }

"</"[a-zA-Z][a-zA-Z0-9-]*[ \t\r\n]*">" {
                                  contar_quebras(yytext);
                                  total_pares_tags++;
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
                                  if (eh_br_ou_img(yytext)) {
                                      total_pares_tags++;
                                  }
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

    printf("\nQuantidade de pares de tags HTML: %d;\n", total_pares_tags);
    printf("Quantidade de linhas: %d;\n", total_linhas);
    printf("Quantidade de caracteres do conteúdo: %d.\n", total_caracteres);

    if (argc > 1) {
        fclose(yyin);
    }
    return 0;
}