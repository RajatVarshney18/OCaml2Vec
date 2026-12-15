	.file ""
	.section .rodata.cst16,"aM",@progbits,16
	.align	16
caml_negf_mask:
	.quad	0x8000000000000000
	.quad	0
	.align	16
caml_absf_mask:
	.quad	0x7fffffffffffffff
	.quad	-1
	.data
	.globl	camlExample__data_begin
camlExample__data_begin:
	.text
	.globl	camlExample__code_begin
camlExample__code_begin:
	.data
	.align	8
	.data
	.align	8
	.quad	3063
camlExample__4:
	.quad	camlExample__fun_294
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__3:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__apply_267
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry3
	.quad	0x300000000000007
	.quad	camlExample__compose_271
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_278
	.data
	.align	8
	.quad	3840
	.globl	camlExample
camlExample:
	.quad	1
	.quad	1
	.quad	1
	.data
	.align	8
	.globl	camlExample__gc_roots
camlExample__gc_roots:
	.quad	camlExample
	.quad	0
	.text
	.align	16
	.globl	camlExample__apply_267
camlExample__apply_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	movq	%rax, %rdi
	movq	%rbx, %rax
	cmpq	(%r14), %r15
	jbe	.L101
.L102:
	movq	(%rdi), %rsi
	movq	%rdi, %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	*%rsi
	.cfi_adjust_cfa_offset 8
.L101:
	call	caml_call_gc@PLT
.L103:
	jmp	.L102
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__apply_267,@function
	.size camlExample__apply_267,. - camlExample__apply_267
	.text
	.align	16
	.globl	camlExample__compose_271
camlExample__compose_271:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L104:
	movq	%rax, (%rsp)
	movq	%rdi, %rax
	cmpq	(%r14), %r15
	jbe	.L105
.L106:
	movq	(%rbx), %rdi
	call	*%rdi
.L108:
	movq	(%rsp), %rbx
	movq	(%rbx), %rdi
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	*%rdi
	.cfi_adjust_cfa_offset 8
.L105:
	call	caml_call_gc@PLT
.L107:
	jmp	.L106
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compose_271,@function
	.size camlExample__compose_271,. - camlExample__compose_271
	.text
	.align	16
	.globl	camlExample__compute_278
camlExample__compute_278:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L109:
	movq	camlExample__4@GOTPCREL(%rip), %rdi
	subq	$80, %r15
	cmpq	(%r14), %r15
	jb	.L110
.L112:
	leaq	8(%r15), %rsi
	addq	$48, %rsi
	movq	$3319, -8(%rsi)
	movq	camlExample__fun_291@GOTPCREL(%rip), %rdx
	movq	%rdx, (%rsi)
	movabsq	$72057594037927941, %rdx
	movq	%rdx, 8(%rsi)
	movq	%rax, 16(%rsi)
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	8(%rax), %rdx
	leaq	-48(%rsi), %rax
	movq	$5367, -8(%rax)
	movq	camlExample__fun_300@GOTPCREL(%rip), %rcx
	movq	%rcx, (%rax)
	movabsq	$72057594037927941, %rcx
	movq	%rcx, 8(%rax)
	movq	%rsi, 16(%rax)
	movq	%rdi, 24(%rax)
	movq	%rdx, 32(%rax)
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__apply_267@PLT
	.cfi_adjust_cfa_offset 8
.L110:
	call	caml_call_gc@PLT
.L111:
	jmp	.L112
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_278,@function
	.size camlExample__compute_278,. - camlExample__compute_278
	.text
	.align	16
	.globl	camlExample__fun_291
camlExample__fun_291:
	.cfi_startproc
.L113:
	movq	16(%rbx), %rbx
	leaq	-1(%rax,%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__fun_291,@function
	.size camlExample__fun_291,. - camlExample__fun_291
	.text
	.align	16
	.globl	camlExample__fun_300
camlExample__fun_300:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L114:
	cmpq	(%r14), %r15
	jbe	.L115
.L116:
	movq	24(%rbx), %rdi
	movq	16(%rbx), %rbx
	movq	%rbx, (%rsp)
	movq	(%rdi), %rsi
	movq	%rdi, %rbx
	call	*%rsi
.L118:
	movq	(%rsp), %rbx
	movq	(%rbx), %rdi
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	*%rdi
	.cfi_adjust_cfa_offset 8
.L115:
	call	caml_call_gc@PLT
.L117:
	jmp	.L116
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__fun_300,@function
	.size camlExample__fun_300,. - camlExample__fun_300
	.text
	.align	16
	.globl	camlExample__fun_294
camlExample__fun_294:
	.cfi_startproc
.L119:
	leaq	-1(%rax,%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__fun_294,@function
	.size camlExample__fun_294,. - camlExample__fun_294
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L120:
	movq	camlExample__3@GOTPCREL(%rip), %rax
	movq	camlExample@GOTPCREL(%rip), %rbx
	movq	%rax, (%rbx)
	movq	camlExample__2@GOTPCREL(%rip), %rax
	movq	%rax, 8(%rbx)
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	%rax, 16(%rbx)
	movl	$1, %eax
	ret
	.cfi_endproc
	.type camlExample__entry,@function
	.size camlExample__entry,. - camlExample__entry
	.data
	.align	8
	.text
	.globl	camlExample__code_end
camlExample__code_end:
	.data
				/* relocation table start */
	.align	8
				/* relocation table end */
	.data
	.quad	0
	.globl	camlExample__data_end
camlExample__data_end:
	.quad	0
	.align	8
	.globl	camlExample__frametable
camlExample__frametable:
	.quad	6
	.quad	.L118
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L121 - .) + 0
	.align	8
	.quad	.L117
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	0
	.align	8
	.quad	.L111
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	2
	.byte	4
	.byte	2
	.align	8
	.quad	.L108
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L121 - .) + 0
	.align	8
	.quad	.L107
	.word	18
	.word	3
	.word	0
	.word	1
	.word	3
	.byte	0
	.align	8
	.quad	.L103
	.word	18
	.word	2
	.word	1
	.word	5
	.byte	0
	.align	8
	.align	4
.L121:
	.long	(.L123 - .) + -939524096
	.long	8912
.L122:
	.ascii	"example.ml\0"
	.align	4
.L123:
	.long	(.L122 - .) + 0
	.ascii	"Example.compose.h\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
