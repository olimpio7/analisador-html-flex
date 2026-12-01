CC = gcc
CFLAGS = -Wall -Wextra
TARGET = analisador

all: $(TARGET)

lex.yy.c: scanner.l
	flex scanner.l

$(TARGET): lex.yy.c
	$(CC) $(CFLAGS) lex.yy.c -o $(TARGET)

clean:
	rm -f $(TARGET) lex.yy.c
