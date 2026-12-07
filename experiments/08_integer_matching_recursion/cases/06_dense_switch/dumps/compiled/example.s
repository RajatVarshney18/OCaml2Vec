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
	.quad	camlExample__compute_267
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
	.globl	camlExample__compute_267
camlExample__compute_267:
	.cfi_startproc
.L106:
	movq	%rax, %rbx
	cmpq	$9, %rbx
	jbe	.L105
	movq	%rbx, %rdi
	sarq	$1, %rdi
	movq	%rbx, %rax
	decq	%rax
	imulq	%rdi, %rax
	incq	%rax
	ret
	.align	4
.L105:
	movq	%rbx, %rax
	sarq	$1, %rax
	leaq	.L107(%rip), %rdx
	movslq	(%rdx,%rax,4), %rax
	addq	%rax, %rdx
	jmp	*%rdx
	.section .rodata
	.align	4
.L107:
	.long	.L104 - .L107
	.long	.L103 - .L107
	.long	.L102 - .L107
	.long	.L101 - .L107
	.long	.L100 - .L107
	.text
	.align	4
.L104:
	movq	%rbx, %rax
	addq	$22, %rax
	ret
	.align	4
.L103:
	movq	%rbx, %rax
	imulq	$17, %rax
	addq	$-16, %rax
	ret
	.align	4
.L102:
	movq	%rbx, %rax
	addq	$46, %rax
	ret
	.align	4
.L101:
	movq	%rbx, %rax
	imulq	$29, %rax
	addq	$-28, %rax
	ret
	.align	4
.L100:
	movq	%rbx, %rax
	addq	$62, %rax
	ret
	.cfi_endproc
	.type camlExample__compute_267,@function
	.size camlExample__compute_267,. - camlExample__compute_267
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L108:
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
	.quad	0
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
