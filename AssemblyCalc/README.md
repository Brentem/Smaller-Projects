# AssemblyCalc
A calculator written in x86-64 assembly used on the command line.
The calculator works only with one operation and two operands.  
This small project came about because I wanted to try creating something using assembly language.
A calculator seemed easy enough to create.

## Getting Started
To make use of this project, one needs to run Linux and have [NASM](https://www.nasm.us/) installed.
One can build the project by using the included [build.sh](build.sh) file.

## Usage
To use the calculator one needs to put the operation and operands as arguments to the program, like shown below.

### Addition
```
./build/main ADD 10 10
```

### Subtraction
```
./build/main SUB 15 10
```

### Multiplication
```
./build/main MUL 7 7
```

### Division
```
./build/main DIV 42 7
```

Division is integer division; the remainder is dropped (`DIV 7 2` prints `3`).

## Errors
On success the result is printed to stdout and the exit status is `0`.
On failure a message is printed to stderr and the exit status is `1`:
* Wrong number of arguments or an unknown operator prints the usage line.
* An operand that is empty, contains anything other than the digits `0`-`9`, or is larger than 18446744073709551615 (the largest 64-bit unsigned integer).
* An `ADD` or `MUL` result that does not fit in 64 bits.
* Division by zero.

## Limitations
* Operands must be non-negative integers. `SUB` can still produce a negative result (`SUB 10 15` prints `-5`).

## Sources Used
* [Modern x64 Assembly](https://www.youtube.com/watch?v=rxsBghsrvpI&list=PLKK11Ligqitg9MOX3-0tFT1Rmh3uJp7kA)
* [x64 Cheat Sheet](https://cs.brown.edu/courses/cs033/docs/guides/x64_cheatsheet.pdf)
* [assembly-tutorial](https://github.com/mschwartz/assembly-tutorial/tree/main)
* [Linux System Call Table](https://www.chromium.org/chromium-os/developer-library/reference/linux-constants/syscalls/)
* [FLAGS register](https://en.wikipedia.org/wiki/FLAGS_register)
* [CMP Instruction Explanation](https://stackoverflow.com/a/61568237)
* [x86_64 Linux Assembly #8 - Subroutine to Print Integers](https://www.youtube.com/watch?v=XuUD0WQ9kaE)
  * https://pastebin.com/PN2jKVae
* [x86_64 Linux Assembly #9 - Command Line Arguments](https://www.youtube.com/watch?v=xtFs1yBVinc)
* [converting Integer to String process ("under the hood")](https://stackoverflow.com/a/67212831)

