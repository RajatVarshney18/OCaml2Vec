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
	.quad	camlExample__change_267
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_271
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
	.globl	camlExample__change_267
camlExample__change_267:
	.cfi_startproc
.L101:
	movq	%rbx, (%rax)
	cmpq	$1, %rbx
	jge	.L100
	movq	camlStdlib@GOTPCREL(%rip), %rax
	movq	16(%rax), %rax
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L100:
	movl	$1, %eax
	ret
	.cfi_endproc
	.type camlExample__change_267,@function
	.size camlExample__change_267,. - camlExample__change_267
	.text
	.align	16
	.globl	camlExample__compute_271
camlExample__compute_271:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L105:
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L106
.L108:
	leaq	8(%r15), %rdi
	movq	%rdi, (%rsp)
	movq	$1024, -8(%rdi)
	movq	%rax, (%rdi)
	leaq	.L104(%rip), %r11
	pushq	%r11
	.cfi_adjust_cfa_offset 8
	pushq	16(%r14)
	.cfi_adjust_cfa_offset 8
	movq	%rsp, 16(%r14)
	movq	%rdi, %rax
	call	camlExample__change_267@PLT
.L109:
	movq	16(%rsp), %rax
	movq	(%rax), %rax
	popq	16(%r14)
	.cfi_adjust_cfa_offset -8
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	.L102
	.align	4
.L104:
	movq	camlStdlib@GOTPCREL(%rip), %rbx
	movq	16(%rbx), %rbx
	cmpq	%rbx, %rax
	jne	.L103
	movq	(%rsp), %rax
	movq	(%rax), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L103:
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L102:
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L106:
	call	caml_call_gc@PLT
.L107:
	jmp	.L108
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_271,@function
	.size camlExample__compute_271,. - camlExample__compute_271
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
	.quad	2
	.quad	.L109
	.word	33
	.word	1
	.word	16
	.align	4
	.long	(.L111 - .) + 0
	.align	8
	.quad	.L107
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	1
	.byte	0
	.align	8
	.align	4
.L111:
	.long	(.L113 - .) + 1073741824
	.long	12384
.L112:
	.ascii	"example.ml\0"
	.align	4
.L113:
	.long	(.L112 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
