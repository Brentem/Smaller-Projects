#!/bin/sh
set -e			# Stop at the first failing command.
cd "$(dirname "$0")"	# Work from the project root, wherever the script is called from.

rm -rf build
mkdir build

nasm -g -f elf64 -I src/ -o build/main.o -l build/main.lst src/main.asm
ld -static -o build/main build/main.o
