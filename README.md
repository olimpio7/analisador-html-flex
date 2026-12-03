# Analisador de Código HTML com Flex

Analisador léxico desenvolvido em C e Flex para o Trabalho Prático II de Compiladores.

O programa lê um código HTML (via arquivo ou entrada padrão no terminal), exibe sua estrutura hierárquica indentada e mostra ao final:
- Quantidade de pares de tags HTML (contabilizando `<br>` e `<img>` como um par);
- Quantidade total de linhas;
- Quantidade de caracteres do conteúdo textual exibido.

## Como compilar

É necessário ter `flex`, `gcc` e `make` instalados:

```bash
make
```

## Como executar

**1. Passando um arquivo HTML como argumento:**

```bash
./analisador testes/pagina_completa.html
```

**2. Digitando direto no terminal :**

```bash
./analisador
```

Digite ou cole o código HTML e pressione `Ctrl + D` para finalizar a entrada e ver o resultado.
