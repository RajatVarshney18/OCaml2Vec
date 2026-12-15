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
	.quad	camlExample__pipeline_267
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
	.globl	camlExample__pipeline_267
camlExample__pipeline_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L101:
	cmpq	(%r14), %r15
	jbe	.L102
.L103:
	testb	$1, %al
	je	.L100
	movq	%rbx, %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L100:
	movq	%rax, (%rsp)
	movq	(%rax), %rdi
	movq	(%rdi), %rsi
	movq	%rbx, %rax
	movq	%rdi, %rbx
	call	*%rsi
.L105:
	movq	%rax, %rbx
	movq	(%rsp), %rax
	movq	8(%rax), %rax
	jmp	.L101
.L102:
	call	caml_call_gc@PLT
.L104:
	jmp	.L103
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__pipeline_267,@function
	.size camlExample__pipeline_267,. - camlExample__pipeline_267
	.text
	.align	16
	.globl	camlExample__fun_283
camlExample__fun_283:
	.cfi_startproc
.L106:
	movq	16(%rbx), %rbx
	leaq	-1(%rax,%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__fun_283,@function
	.size camlExample__fun_283,. - camlExample__fun_283
	.text
	.align	16
	.globl	camlExample__fun_286
camlExample__fun_286:
	.cfi_startproc
.L107:
	movq	16(%rbx), %rbx
	subq	%rbx, %rax
	incq	%rax
	ret
	.cfi_endproc
	.type camlExample__fun_286,@function
	.size camlExample__fun_286,. - camlExample__fun_286
	.text
	.align	16
	.globl	camlExample__compute_272
camlExample__compute_272:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L108:
	movq	%rax, %rdi
	subq	$112, %r15
	cmpq	(%r14), %r15
	jb	.L109
.L111:
	leaq	8(%r15), %rax
	addq	$80, %rax
	movq	$3319, -8(%rax)
	movq	camlExample__fun_286@GOTPCREL(%rip), %rsi
	movq	%rsi, (%rax)
	movabsq	$72057594037927941, %rsi
	movq	%rsi, 8(%rax)
	movq	%rbx, 16(%rax)
	leaq	-24(%rax), %rbx
	movq	$2048, -8(%rbx)
	movq	%rax, (%rbx)
	movq	$1, 8(%rbx)
	leaq	-32(%rbx), %rsi
	movq	$3319, -8(%rsi)
	movq	camlExample__fun_283@GOTPCREL(%rip), %rax
	movq	%rax, (%rsi)
	movabsq	$72057594037927941, %rax
	movq	%rax, 8(%rsi)
	movq	%rdi, 16(%rsi)
	leaq	-24(%rsi), %rax
	movq	$2048, -8(%rax)
	movq	%rsi, (%rax)
	movq	%rbx, 8(%rax)
	movq	%rdi, %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__pipeline_267@PLT
	.cfi_adjust_cfa_offset 8
.L109:
	call	caml_call_gc@PLT
.L110:
	jmp	.L111
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_272,@function
	.size camlExample__compute_272,. - camlExample__compute_272
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L112:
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
	.quad	.L110
	.word	18
	.word	2
	.word	3
	.word	5
	.byte	4
	.byte	1
	.byte	2
	.byte	1
	.byte	2
	.align	8
	.quad	.L105
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L113 - .) + 0
	.align	8
	.quad	.L104
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	0
	.align	8
	.align	4
.L113:
	.long	(.L115 - .) + -1879048192
	.long	12784
.L114:
	.ascii	"example.ml\0"
	.align	4
.L115:
	.long	(.L114 - .) + 0
	.ascii	"Example.pipeline\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
