# linux-minishell_x86

A small Linux mini shell written entirely in x86_64 NASM with no libc.

This was made for fun and is not a dependable replacement for Bash.

It currently supports 26 commands.

## Building

Requires Linux x86_64 and NASM.

sudo apt install nasm binutils
nasm -f elf64 main.asm -o main.o  
ld main.o -o minishell
./minishell

Type "help" inside the shell for descriptions
