; Code taken from: https://www.daniweb.com/programming/software-development/threads/58667/assembly-language-comparing-strings
; Compares two null-terminated strings for equality.
; rsi - Pointer to the user input (null-terminated).
; rdi - Pointer to the expected string (null-terminated).
; rax - [Return] 1 if equal, 0 otherwise.
; Clobbers rcx, rsi and rdi.
str_cmp_equal:
	cld			; Make string instructions move forward through memory.
	push rdi		; Save start of expected.
	mov  rcx, -1
	xor  eax, eax
	repne scasb		; Scan expected for 0 (AL = 0); advances RDI.
	not  rcx		; RCX = len(expected) + 1 (includes the terminator).
	pop  rdi		; Restore start of expected.
	repe cmpsb		; Compare up to RCX bytes, stop at the first mismatch.
	sete al
	ret
