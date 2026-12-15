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
camlExample__2:
	.quad	camlExample__cell_267
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_270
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
	.globl	camlExample__cell_267
camlExample__cell_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L101
.L103:
	leaq	8(%r15), %rbx
	movq	$1024, -8(%rbx)
	movq	%rax, (%rbx)
	movq	%rbx, %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L101:
	call	caml_call_gc@PLT
.L102:
	jmp	.L103
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__cell_267,@function
	.size camlExample__cell_267,. - camlExample__cell_267
	.text
	.align	16
	.globl	camlExample__compute_270
camlExample__compute_270:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L104:
	movq	%rax, (%rsp)
	movq	%rbx, 16(%rsp)
	call	camlExample__cell_267@PLT
.L105:
	movq	%rax, 8(%rsp)
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L106
.L108:
	leaq	8(%r15), %rax
	movq	$2048, -8(%rax)
	movq	(%rsp), %rbx
	movq	%rbx, (%rax)
	movq	16(%rsp), %rbx
	movq	%rbx, 8(%rax)
	call	camlExample__cell_267@PLT
.L109:
	movq	8(%rsp), %rdi
	movq	16(%rsp), %rbx
	movq	%rbx, (%rdi)
	movq	(%rax), %rax
	movq	(%rax), %rbx
	movq	(%rdi), %rax
	subq	%rbx, %rax
	incq	%rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
.L106:
	call	caml_call_gc@PLT
.L107:
	jmp	.L108
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_270,@function
	.size camlExample__compute_270,. - camlExample__compute_270
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L110:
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
	.quad	.L109
	.word	33
	.word	2
	.word	8
	.word	16
	.align	4
	.long	(.L111 - .) + 0
	.align	8
	.quad	.L107
	.word	34
	.word	3
	.word	0
	.word	8
	.word	16
	.byte	1
	.byte	1
	.align	8
	.quad	.L105
	.word	33
	.word	2
	.word	0
	.word	16
	.align	4
	.long	(.L112 - .) + 0
	.align	8
	.quad	.L102
	.word	18
	.word	1
	.word	1
	.byte	1
	.byte	0
	.align	8
	.align	4
.L111:
	.long	(.L114 - .) + -1946157056
	.long	12688
	.align	4
.L112:
	.long	(.L114 - .) + 1073741824
	.long	12448
.L113:
	.ascii	"example.ml\0"
	.align	4
.L114:
	.long	(.L113 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
