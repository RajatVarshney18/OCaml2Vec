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
	.quad	camlExample__fun_284
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry3
	.quad	0x300000000000007
	.quad	camlExample__fold_left_267
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_273
	.data
	.align	8
	.quad	2816
	.globl	camlExample
camlExample:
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
	.globl	camlExample__fold_left_267
camlExample__fold_left_267:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L101:
	movq	%rax, %rsi
	movq	%rbx, %rax
	cmpq	(%r14), %r15
	jbe	.L102
.L103:
	testb	$1, %dil
	je	.L100
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.align	4
.L100:
	movq	%rsi, (%rsp)
	movq	8(%rdi), %rbx
	movq	%rbx, 8(%rsp)
	movq	(%rdi), %rbx
	movq	%rsi, %rdi
	call	caml_apply2@PLT
.L105:
	movq	%rax, %rbx
	movq	(%rsp), %rax
	movq	8(%rsp), %rdi
	jmp	.L101
.L102:
	call	caml_call_gc@PLT
.L104:
	jmp	.L103
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__fold_left_267,@function
	.size camlExample__fold_left_267,. - camlExample__fold_left_267
	.text
	.align	16
	.globl	camlExample__fun_284
camlExample__fun_284:
	.cfi_startproc
.L106:
	addq	%rax, %rax
	subq	%rbx, %rax
	ret
	.cfi_endproc
	.type camlExample__fun_284,@function
	.size camlExample__fun_284,. - camlExample__fun_284
	.text
	.align	16
	.globl	camlExample__compute_273
camlExample__compute_273:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L107:
	subq	$48, %r15
	cmpq	(%r14), %r15
	jb	.L108
.L110:
	leaq	8(%r15), %rsi
	addq	$24, %rsi
	movq	$2048, -8(%rsi)
	movq	%rbx, (%rsi)
	movq	$1, 8(%rsi)
	leaq	-24(%rsi), %rdi
	movq	$2048, -8(%rdi)
	movq	%rax, (%rdi)
	movq	%rsi, 8(%rdi)
	movl	$3, %ebx
	movq	camlExample__3@GOTPCREL(%rip), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__fold_left_267@PLT
	.cfi_adjust_cfa_offset 8
.L108:
	call	caml_call_gc@PLT
.L109:
	jmp	.L110
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_273,@function
	.size camlExample__compute_273,. - camlExample__compute_273
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L111:
	movq	camlExample__2@GOTPCREL(%rip), %rax
	movq	camlExample@GOTPCREL(%rip), %rbx
	movq	%rax, (%rbx)
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	%rax, 8(%rbx)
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
	.quad	.L109
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	2
	.byte	1
	.byte	1
	.align	8
	.quad	.L105
	.word	33
	.word	2
	.word	0
	.word	8
	.align	4
	.long	(.L112 - .) + 0
	.align	8
	.quad	.L104
	.word	34
	.word	3
	.word	1
	.word	5
	.word	7
	.byte	0
	.align	8
	.align	4
.L112:
	.long	(.L114 - .) + -1946157056
	.long	12704
.L113:
	.ascii	"example.ml\0"
	.align	4
.L114:
	.long	(.L113 - .) + 0
	.ascii	"Example.fold_left\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
