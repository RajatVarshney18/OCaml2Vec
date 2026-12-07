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
camlExample__1:
	.quad	camlExample__factorial_267
	.quad	0x100000000000005
	.data
	.align	8
	.quad	1792
	.globl	camlExample
camlExample:
	.quad	1
	.data
	.align	8
	.globl	camlExample__gc_roots
camlExample__gc_roots:
	.quad	camlExample
	.quad	0
	.text
	.align	16
	.globl	camlExample__factorial_267
camlExample__factorial_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L101:
	cmpq	$1, %rax
	je	.L100
	movq	%rax, (%rsp)
	addq	$-2, %rax
	call	camlExample__factorial_267@PLT
.L102:
	movq	%rax, %rbx
	sarq	$1, %rbx
	movq	(%rsp), %rax
	decq	%rax
	imulq	%rbx, %rax
	incq	%rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L100:
	movl	$3, %eax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__factorial_267,@function
	.size camlExample__factorial_267,. - camlExample__factorial_267
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L103:
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	camlExample@GOTPCREL(%rip), %rbx
	movq	%rax, (%rbx)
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
	.quad	1
	.quad	.L102
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L104 - .) + 0
	.align	8
	.align	4
.L104:
	.long	(.L106 - .) + 2013265920
	.long	16592
.L105:
	.ascii	"example.ml\0"
	.align	4
.L106:
	.long	(.L105 - .) + 0
	.ascii	"Example.factorial\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
