#ifndef ANALISADOR_H
#define ANALISADOR_H

#include <stdio.h>

extern FILE *yyin;
int yylex(void);

void imprimir_estatisticas(void);

#endif