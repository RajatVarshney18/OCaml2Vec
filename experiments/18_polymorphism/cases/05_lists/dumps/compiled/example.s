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
	.quad	camlExample__head_267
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
	.globl	camlExample__head_267
camlExample__head_267:
	.cfi_startproc
.L101:
	testb	$1, %bl
	je	.L100
	ret
	.align	4
.L100:
	movq	(%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__head_267,@function
	.size camlExample__head_267,. - camlExample__head_267
	.text
	.align	16
	.globl	camlExample__compute_272
camlExample__compute_272:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L104:
	movq	%rax, (%rsp)
	movq	%rbx, %rdi
	movq	%rdi, 8(%rsp)
	cmpq	$1, %rax
	jge	.L103
	movl	$1, %ebx
	jmp	.L102
	.align	4
.L103:
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L105
.L107:
	leaq	8(%r15), %rbx
	movq	$2048, -8(%rbx)
	movq	%rax, (%rbx)
	movq	$1, 8(%rbx)
.L102:
	movq	%rdi, %rax
	call	camlExample__head_267@PLT
.L108:
	movq	%rax, 16(%rsp)
	subq	$72, %r15
	cmpq	(%r14), %r15
	jb	.L109
.L111:
	leaq	8(%r15), %rax
	addq	$48, %rax
	movq	$2048, -8(%rax)
	movq	(%rsp), %rdi
	movq	%rdi, (%rax)
	movq	8(%rsp), %rbx
	movq	%rbx, 8(%rax)
	leaq	-24(%rax), %rbx
	movq	$2048, -8(%rbx)
	movq	%rax, (%rbx)
	movq	$1, 8(%rbx)
	leaq	-24(%rbx), %rax
	movq	$2048, -8(%rax)
	movq	%rdi, (%rax)
	movq	%rdi, 8(%rax)
	call	camlExample__head_267@PLT
.L112:
	addq	$8, %rax
	movq	(%rax), %rbx
	movq	16(%rsp), %rax
	subq	%rbx, %rax
	incq	%rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
.L109:
	call	caml_call_gc@PLT
.L110:
	jmp	.L111
.L105:
	call	caml_call_gc@PLT
.L106:
	jmp	.L107
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_272,@function
	.size camlExample__compute_272,. - camlExample__compute_272
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L113:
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
	.quad	4
	.quad	.L112
	.word	33
	.word	1
	.word	16
	.align	4
	.long	(.L114 - .) + 0
	.align	8
	.quad	.L110
	.word	34
	.word	3
	.word	0
	.word	8
	.word	16
	.byte	3
	.byte	1
	.byte	1
	.byte	1
	.align	8
	.quad	.L108
	.word	33
	.word	2
	.word	0
	.word	8
	.align	4
	.long	(.L115 - .) + 0
	.align	8
	.quad	.L106
	.word	34
	.word	4
	.word	0
	.word	1
	.word	5
	.word	8
	.byte	1
	.byte	1
	.align	8
	.align	4
.L114:
	.long	(.L117 - .) + 2013265920
	.long	16544
	.align	4
.L115:
	.long	(.L117 - .) + -1342177280
	.long	12448
.L116:
	.ascii	"example.ml\0"
	.align	4
.L117:
	.long	(.L116 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
