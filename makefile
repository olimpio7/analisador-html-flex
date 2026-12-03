CC = gcc
CFLAGS = -Wall -Wextra
TARGET = analisador

all: $(TARGET)

lex.yy.c: scanner.l analisador.h
	flex scanner.l

$(TARGET): lex.yy.c main.c analisador.h
	$(CC) $(CFLAGS) lex.yy.c main.c -o $(TARGET)

clean:
	rm -f $(TARGET) lex.yy.c