; NASM (Intel) syntax used -> (destination, source)
bits 64
default rel			; Make every [label] memory reference RIP-relative.

; Linux syscall numbers and file descriptors.
SYS_WRITE	equ	1
SYS_EXIT	equ	60
STDOUT		equ	1
STDERR		equ	2

; Output buffer: up to 20 digits (largest u64 is 18446744073709551615),
; an optional '-' for negative SUB results, and a trailing '\n'.
NUM_BUF_SIZE	equ	22

section .rodata			; Read-only data.
add_msg:	db	"ADD", 0
sub_msg:	db	"SUB", 0
mul_msg:	db	"MUL", 0
div_msg:	db	"DIV", 0

usage_msg:	db	"Usage: main <ADD|SUB|MUL|DIV> <operand1> <operand2>", 10
usage_len	equ	$ - usage_msg
invalid_msg:	db	"Error: operands must be non-negative integers that fit in 64 bits.", 10
invalid_len	equ	$ - invalid_msg
overflow_msg:	db	"Error: result does not fit in 64 bits.", 10
overflow_len	equ	$ - overflow_msg
div_zero_msg:	db	"Error: division by zero.", 10
div_zero_len	equ	$ - div_zero_msg

section .bss			; Zero-initialised data; takes no space in the binary.
num_buf:	resb	NUM_BUF_SIZE

section .text
	global _start

; Register use in _start:
; r12 - Pointer to the operator string.
; r13 - operand1
; r14 - operand2
; r15 - 1 if the result is negative, otherwise 0.
_start:
	xor r15d, r15d

	pop rax			; argc
	cmp rax, 4		; Program name + operator + 2 operands.
	jne .usage_error

	pop rax			; argv[0]: program name (unused).
	pop r12			; argv[1]: ADD, SUB, MUL or DIV.

	pop rdi			; argv[2]: operand1 string.
	call convert_str_to_int
	jc .invalid_error
	mov r13, rax

	pop rdi			; argv[3]: operand2 string.
	call convert_str_to_int
	jc .invalid_error
	mov r14, rax

	; NOTE: r12 holds the address of the operator string, so it is passed as is.
	; NOTE: lea loads the address of add_msg (not the bytes stored there).
	mov rsi, r12
	lea rdi, [add_msg]
	call str_cmp_equal
	test eax, eax
	jnz .do_add

	mov rsi, r12
	lea rdi, [sub_msg]
	call str_cmp_equal
	test eax, eax
	jnz .do_sub

	mov rsi, r12
	lea rdi, [mul_msg]
	call str_cmp_equal
	test eax, eax
	jnz .do_mul

	mov rsi, r12
	lea rdi, [div_msg]
	call str_cmp_equal
	test eax, eax
	jnz .do_div

	jmp .usage_error	; Unknown operator.

.do_add:
	mov rax, r13
	add rax, r14
	jc .overflow_error	; CF set: the unsigned sum needs more than 64 bits.
	jmp .print_result

.do_sub:
	mov rax, r13
	sub rax, r14
	jnc .print_result	; CF clear: no borrow, so the result is >= 0.
	neg rax			; Borrow: print -(operand2 - operand1) instead.
	mov r15d, 1
	jmp .print_result

.do_mul:
	mov rax, r13
	mul r14			; RDX:RAX = RAX * r14
	jc .overflow_error	; CF set: the high half (RDX) is non-zero.
	jmp .print_result

.do_div:
	test r14, r14
	jz .div_zero_error	; div by 0 would raise #DE (SIGFPE).
	mov rax, r13
	xor edx, edx		; div divides RDX:RAX, so the high half must be 0.
	div r14			; RAX = quotient, RDX = remainder.

.print_result:
	; The text is built backwards from the end of num_buf: '\n', digits, optional '-'.
	lea rsi, [num_buf + NUM_BUF_SIZE - 1]
	mov byte [rsi], 10	; Line feed in the last byte.
	mov rdi, rax
	call convert_int_to_str	; RAX = pointer to the first digit.

	test r15d, r15d
	jz .write_result
	dec rax
	mov byte [rax], '-'

.write_result:
	mov rsi, rax
	lea rdx, [num_buf + NUM_BUF_SIZE]
	sub rdx, rsi		; Length = end of buffer - start of text.
	mov edi, STDOUT
	call write
	test rax, rax
	js .write_failed	; Negative return value = -errno.

	xor edi, edi		; Exit status 0: success.
	jmp exit

.write_failed:
	mov edi, 1
	jmp exit

.usage_error:
	lea rsi, [usage_msg]
	mov edx, usage_len
	jmp .error_exit

.invalid_error:
	lea rsi, [invalid_msg]
	mov edx, invalid_len
	jmp .error_exit

.overflow_error:
	lea rsi, [overflow_msg]
	mov edx, overflow_len
	jmp .error_exit

.div_zero_error:
	lea rsi, [div_zero_msg]
	mov edx, div_zero_len

.error_exit:
	mov edi, STDERR
	call write
	mov edi, 1		; Exit status 1: failure.
	jmp exit

; rdi - File descriptor.
; rsi - Pointer to the bytes to write.
; rdx - Number of bytes to write.
; rax - [Return] Number of bytes written, or -errno on failure.
write:
	mov eax, SYS_WRITE
	syscall			; NOTE: syscall clobbers rcx and r11.
	ret

; rdi - Exit status.
exit:
	mov eax, SYS_EXIT
	syscall

%include "conversion.asm"
%include "str_cmp.asm"
