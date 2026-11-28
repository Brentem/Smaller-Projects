; Converts an unsigned integer to decimal text.
; Digits are written backwards (lowest digit first), so no shifting is needed.
; rdi - Unsigned integer to convert.
; rsi - Pointer one past the last byte the digits may use.
;       The caller must reserve at least 20 bytes before it (the max digits of a u64).
; rax - [Return] Pointer to the first digit.
convert_int_to_str:
	mov rax, rdi		; Dividend.
	mov ecx, 10		; Divisor.
.next_digit:
	xor edx, edx		; div divides RDX:RAX, so the high half must be 0.
	div rcx			; RAX = quotient, RDX = remainder (the lowest digit).
	add dl, '0'		; Turn 0-9 into the ASCII characters '0'-'9'.
	dec rsi
	mov [rsi], dl
	test rax, rax
	jnz .next_digit		; do-while, so the value 0 still produces "0".

	mov rax, rsi
	ret

; Converts a decimal string to an unsigned integer using Horner's method:
; for each digit (left to right), total = total * 10 + digit.
; rdi - Pointer to a null-terminated string.
; rax - [Return] The converted value.
; CF  - [Return] Set if the string is empty, contains a non-digit,
;       or the value does not fit in 64 bits. Clear on success.
convert_str_to_int:
	xor eax, eax		; total = 0
	mov r8d, 10		; Multiplier.

	movzx ecx, byte [rdi]
	test cl, cl
	jz .invalid		; An empty string is not a number.

.next_char:
	sub ecx, '0'		; '0'-'9' -> 0-9.
	cmp ecx, 9
	ja .invalid		; Unsigned compare also catches characters below '0' (they wrap around).
	mul r8			; RDX:RAX = total * 10
	jc .invalid		; CF set: the product needs more than 64 bits.
	add rax, rcx		; total += digit
	jc .invalid		; CF set: the sum wrapped past 2^64 - 1.

	inc rdi
	movzx ecx, byte [rdi]
	test cl, cl
	jnz .next_char		; Stop at the null terminator.

	clc			; Success.
	ret

.invalid:
	stc			; Failure.
	ret
