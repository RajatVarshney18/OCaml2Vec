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
camlExample__1:
	.quad	caml_curry3
	.quad	0x300000000000007
	.quad	camlExample__product_of_sums_267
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
	.globl	camlExample__product_of_sums_267
camlExample__product_of_sums_267:
	.cfi_startproc
.L100:
	leaq	-1(%rbx,%rdi), %rdi
	sarq	$1, %rdi
	leaq	-2(%rax,%rbx), %rax
	imulq	%rdi, %rax
	incq	%rax
	ret
	.cfi_endproc
	.type camlExample__product_of_sums_267,@function
	.size camlExample__product_of_sums_267,. - camlExample__product_of_sums_267
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L101:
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
