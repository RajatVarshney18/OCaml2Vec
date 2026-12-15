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
camlExample__3:
	.quad	camlExample__fun_285
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry3
	.quad	0x300000000000007
	.quad	camlExample__compare_results_267
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_272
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
	.globl	camlExample__compare_results_267
camlExample__compare_results_267:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L100:
	movq	%rax, (%rsp)
	movq	%rdi, %rax
	movq	%rax, 8(%rsp)
	movq	(%rbx), %rdi
	call	*%rdi
.L101:
	movq	%rax, 16(%rsp)
	movq	(%rsp), %rbx
	movq	(%rbx), %rdi
	movq	8(%rsp), %rax
	call	*%rdi
.L102:
	movq	16(%rsp), %rbx
	subq	%rbx, %rax
	incq	%rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compare_results_267,@function
	.size camlExample__compare_results_267,. - camlExample__compare_results_267
	.text
	.align	16
	.globl	camlExample__fun_282
camlExample__fun_282:
	.cfi_startproc
.L103:
	movq	16(%rbx), %rbx
	leaq	-1(%rax,%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__fun_282,@function
	.size camlExample__fun_282,. - camlExample__fun_282
	.text
	.align	16
	.globl	camlExample__fun_285
camlExample__fun_285:
	.cfi_startproc
.L104:
	leaq	-1(%rax,%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__fun_285,@function
	.size camlExample__fun_285,. - camlExample__fun_285
	.text
	.align	16
	.globl	camlExample__compute_272
camlExample__compute_272:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L105:
	movq	%rbx, %rdi
	subq	$32, %r15
	cmpq	(%r14), %r15
	jb	.L106
.L108:
	leaq	8(%r15), %rsi
	movq	$3319, -8(%rsi)
	movq	camlExample__fun_282@GOTPCREL(%rip), %rbx
	movq	%rbx, (%rsi)
	movabsq	$72057594037927941, %rbx
	movq	%rbx, 8(%rsi)
	movq	%rax, 16(%rsi)
	movq	camlExample__3@GOTPCREL(%rip), %rbx
	movq	%rsi, %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__compare_results_267@PLT
	.cfi_adjust_cfa_offset 8
.L106:
	call	caml_call_gc@PLT
.L107:
	jmp	.L108
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_272,@function
	.size camlExample__compute_272,. - camlExample__compute_272
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L109:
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
	.quad	.L107
	.word	18
	.word	2
	.word	1
	.word	5
	.byte	1
	.byte	2
	.align	8
	.quad	.L102
	.word	33
	.word	1
	.word	16
	.align	4
	.long	(.L110 - .) + 0
	.align	8
	.quad	.L101
	.word	33
	.word	2
	.word	0
	.word	8
	.align	4
	.long	(.L111 - .) + 0
	.align	8
	.align	4
.L111:
	.long	(.L113 - .) + -805306368
	.long	4880
	.align	4
.L110:
	.long	(.L113 - .) + -1207959552
	.long	4784
.L112:
	.ascii	"example.ml\0"
	.align	4
.L113:
	.long	(.L112 - .) + 0
	.ascii	"Example.compare_results\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
