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
camlExample__2:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__run_267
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
	.globl	camlExample__run_267
camlExample__run_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	cmpq	(%r14), %r15
	jbe	.L101
.L102:
	movq	(%rax), %rdi
	movq	%rdi, (%rsp)
	movq	8(%rax), %rdi
	movq	(%rdi), %rsi
	movq	%rbx, %rax
	movq	%rdi, %rbx
	call	*%rsi
.L104:
	movq	(%rsp), %rbx
	movq	(%rbx), %rdi
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	*%rdi
	.cfi_adjust_cfa_offset 8
.L101:
	call	caml_call_gc@PLT
.L103:
	jmp	.L102
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__run_267,@function
	.size camlExample__run_267,. - camlExample__run_267
	.text
	.align	16
	.globl	camlExample__fun_285
camlExample__fun_285:
	.cfi_startproc
.L105:
	movq	16(%rbx), %rbx
	leaq	-1(%rbx,%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__fun_285,@function
	.size camlExample__fun_285,. - camlExample__fun_285
	.text
	.align	16
	.globl	camlExample__fun_288
camlExample__fun_288:
	.cfi_startproc
.L106:
	movq	16(%rbx), %rbx
	subq	%rbx, %rax
	incq	%rax
	ret
	.cfi_endproc
	.type camlExample__fun_288,@function
	.size camlExample__fun_288,. - camlExample__fun_288
	.text
	.align	16
	.globl	camlExample__compute_273
camlExample__compute_273:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L107:
	movq	%rax, %rdi
	subq	$88, %r15
	cmpq	(%r14), %r15
	jb	.L108
.L110:
	leaq	8(%r15), %rsi
	addq	$56, %rsi
	movq	$3319, -8(%rsi)
	movq	camlExample__fun_288@GOTPCREL(%rip), %rax
	movq	%rax, (%rsi)
	movabsq	$72057594037927941, %rax
	movq	%rax, 8(%rsi)
	movq	%rbx, 16(%rsi)
	leaq	-32(%rsi), %rbx
	movq	$3319, -8(%rbx)
	movq	camlExample__fun_285@GOTPCREL(%rip), %rax
	movq	%rax, (%rbx)
	movabsq	$72057594037927941, %rax
	movq	%rax, 8(%rbx)
	movq	%rdi, 16(%rbx)
	leaq	-24(%rbx), %rax
	movq	$2048, -8(%rax)
	movq	%rbx, (%rax)
	movq	%rsi, 8(%rax)
	movq	%rdi, %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__run_267@PLT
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
	.word	3
	.word	5
	.byte	3
	.byte	1
	.byte	2
	.byte	2
	.align	8
	.quad	.L104
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L112 - .) + 0
	.align	8
	.quad	.L103
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	0
	.align	8
	.align	4
.L112:
	.long	(.L114 - .) + 1879048192
	.long	8560
.L113:
	.ascii	"example.ml\0"
	.align	4
.L114:
	.long	(.L113 - .) + 0
	.ascii	"Example.run\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
