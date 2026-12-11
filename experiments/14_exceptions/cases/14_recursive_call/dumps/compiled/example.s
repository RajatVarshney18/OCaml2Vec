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
	.quad	camlExample__check_267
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
	.globl	camlExample__check_267
camlExample__check_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L102:
	cmpq	$1, %rax
	jne	.L100
	cmpq	$1, %rbx
	jge	.L101
	movq	camlStdlib@GOTPCREL(%rip), %rax
	movq	16(%rax), %rax
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L101:
	movq	%rbx, %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L100:
	addq	$-2, %rax
	call	camlExample__check_267@PLT
.L103:
	addq	$2, %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__check_267,@function
	.size camlExample__check_267,. - camlExample__check_267
	.text
	.align	16
	.globl	camlExample__compute_270
camlExample__compute_270:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L107:
	movq	%rax, %rdi
	movq	%rbx, (%rsp)
	leaq	.L106(%rip), %r11
	pushq	%r11
	.cfi_adjust_cfa_offset 8
	pushq	16(%r14)
	.cfi_adjust_cfa_offset 8
	movq	%rsp, 16(%r14)
	movl	$7, %eax
	movq	%rdi, %rbx
	call	camlExample__check_267@PLT
.L108:
	movq	16(%rsp), %rbx
	addq	%rbx, %rax
	decq	%rax
	popq	16(%r14)
	.cfi_adjust_cfa_offset -8
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	.L104
	.align	4
.L106:
	movq	camlStdlib@GOTPCREL(%rip), %rbx
	movq	16(%rbx), %rbx
	cmpq	%rbx, %rax
	jne	.L105
	movq	(%rsp), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L105:
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L104:
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_270,@function
	.size camlExample__compute_270,. - camlExample__compute_270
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
	.quad	2
	.quad	.L108
	.word	33
	.word	1
	.word	16
	.align	4
	.long	(.L110 - .) + 0
	.align	8
	.quad	.L103
	.word	17
	.word	0
	.align	4
	.long	(.L111 - .) + 0
	.align	8
	.align	4
.L111:
	.long	(.L113 - .) + 1744830464
	.long	5329
	.align	4
.L110:
	.long	(.L114 - .) + 2080374784
	.long	8544
.L112:
	.ascii	"example.ml\0"
	.align	4
.L113:
	.long	(.L112 - .) + 0
	.ascii	"Example.check\0"
	.align	4
.L114:
	.long	(.L112 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
