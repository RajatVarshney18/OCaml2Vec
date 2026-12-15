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
	.quad	4087
camlExample__3:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__add_267
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__apply_271
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_275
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
	.globl	camlExample__add_267
camlExample__add_267:
	.cfi_startproc
.L100:
	leaq	-1(%rax,%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__add_267,@function
	.size camlExample__add_267,. - camlExample__add_267
	.text
	.align	16
	.globl	camlExample__apply_271
camlExample__apply_271:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L101:
	movq	%rax, %rdi
	movq	%rbx, %rax
	cmpq	(%r14), %r15
	jbe	.L102
.L103:
	movq	(%rdi), %rsi
	movq	%rdi, %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	*%rsi
	.cfi_adjust_cfa_offset 8
.L102:
	call	caml_call_gc@PLT
.L104:
	jmp	.L103
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__apply_271,@function
	.size camlExample__apply_271,. - camlExample__apply_271
	.text
	.align	16
	.globl	camlExample__fun_290
camlExample__fun_290:
	.cfi_startproc
.L105:
	movq	%rax, %rdi
	movq	16(%rbx), %rax
	movq	%rdi, %rbx
	jmp	camlExample__add_267@PLT
	.cfi_endproc
	.type camlExample__fun_290,@function
	.size camlExample__fun_290,. - camlExample__fun_290
	.text
	.align	16
	.globl	camlExample__compute_275
camlExample__compute_275:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L110:
	movq	%rbx, (%rsp)
	leaq	.L108(%rip), %r11
	pushq	%r11
	.cfi_adjust_cfa_offset 8
	pushq	16(%r14)
	.cfi_adjust_cfa_offset 8
	movq	%rsp, 16(%r14)
	cmpq	$1, %rax
	jge	.L109
	movq	camlStdlib@GOTPCREL(%rip), %rax
	movq	16(%rax), %rax
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L109:
	movq	camlExample@GOTPCREL(%rip), %rdi
	movq	(%rdi), %rdi
	subq	$40, %r15
	cmpq	(%r14), %r15
	jb	.L111
.L113:
	leaq	8(%r15), %rsi
	movq	$4343, -8(%rsi)
	movq	camlExample__fun_290@GOTPCREL(%rip), %rdx
	movq	%rdx, (%rsi)
	movabsq	$72057594037927941, %rdx
	movq	%rdx, 8(%rsi)
	movq	%rax, 16(%rsi)
	movq	%rdi, 24(%rsi)
	movq	%rsi, %rax
	call	camlExample__apply_271@PLT
.L114:
	popq	16(%r14)
	.cfi_adjust_cfa_offset -8
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	.L106
	.align	4
.L108:
	movq	camlStdlib@GOTPCREL(%rip), %rbx
	movq	16(%rbx), %rbx
	cmpq	%rbx, %rax
	jne	.L107
	movq	(%rsp), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L107:
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L106:
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L111:
	call	caml_call_gc@PLT
.L112:
	jmp	.L113
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_275,@function
	.size camlExample__compute_275,. - camlExample__compute_275
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L115:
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
	.quad	3
	.quad	.L114
	.word	33
	.word	1
	.word	16
	.align	4
	.long	(.L116 - .) + 0
	.align	8
	.quad	.L112
	.word	34
	.word	4
	.word	1
	.word	3
	.word	5
	.word	16
	.byte	1
	.byte	3
	.align	8
	.quad	.L104
	.word	18
	.word	2
	.word	1
	.word	5
	.byte	0
	.align	8
	.align	4
.L116:
	.long	(.L118 - .) + 1073741824
	.long	13425
.L117:
	.ascii	"example.ml\0"
	.align	4
.L118:
	.long	(.L117 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
