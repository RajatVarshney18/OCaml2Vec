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
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_267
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
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L107:
	leaq	.L103(%rip), %r11
	pushq	%r11
	.cfi_adjust_cfa_offset 8
	pushq	16(%r14)
	.cfi_adjust_cfa_offset 8
	movq	%rsp, 16(%r14)
	cmpq	$1, %rax
	jge	.L106
	movq	%rbx, 24(%rsp)
	movq	%rax, 16(%rsp)
	movq	camlStdlib@GOTPCREL(%rip), %rax
	movq	16(%rax), %rax
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L106:
	cmpq	$1, %rbx
	jne	.L105
	movq	%rbx, 24(%rsp)
	movq	%rax, 16(%rsp)
	movq	camlStdlib@GOTPCREL(%rip), %rax
	movq	56(%rax), %rax
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L105:
	leaq	-1(%rax,%rbx), %rax
.L104:
	popq	16(%r14)
	.cfi_adjust_cfa_offset -8
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	.L100
	.align	4
.L103:
	movq	camlStdlib@GOTPCREL(%rip), %rbx
	movq	16(%rbx), %rdi
	cmpq	%rdi, %rax
	jne	.L102
	movq	8(%rsp), %rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.align	4
.L102:
	movq	56(%rbx), %rbx
	cmpq	%rbx, %rax
	jne	.L101
	movq	(%rsp), %rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.align	4
.L101:
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L100:
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.cfi_adjust_cfa_offset -24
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
