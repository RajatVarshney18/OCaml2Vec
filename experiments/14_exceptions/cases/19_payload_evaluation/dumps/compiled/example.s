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
	.quad	camlExample__check_268
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_271
	.data
	.align	8
	.quad	3840
	.globl	camlExample
camlExample:
	.quad	1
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
	.globl	camlExample__check_268
camlExample__check_268:
	.cfi_startproc
.L101:
	cmpq	$1, %rax
	jge	.L100
	movq	camlStdlib@GOTPCREL(%rip), %rax
	movq	16(%rax), %rax
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L100:
	ret
	.cfi_endproc
	.type camlExample__check_268,@function
	.size camlExample__check_268,. - camlExample__check_268
	.text
	.align	16
	.globl	camlExample__compute_271
camlExample__compute_271:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L105:
	movq	%rbx, (%rsp)
	leaq	.L104(%rip), %r11
	pushq	%r11
	.cfi_adjust_cfa_offset 8
	pushq	16(%r14)
	.cfi_adjust_cfa_offset 8
	movq	%rsp, 16(%r14)
	call	camlExample__check_268@PLT
.L106:
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L107
.L109:
	leaq	8(%r15), %rbx
	movq	$2048, -8(%rbx)
	movq	camlExample@GOTPCREL(%rip), %rdi
	movq	(%rdi), %rdi
	movq	%rdi, (%rbx)
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.cfi_adjust_cfa_offset -16
.L104:
	movq	camlStdlib@GOTPCREL(%rip), %rbx
	movq	16(%rbx), %rbx
	cmpq	%rbx, %rax
	jne	.L103
	movq	(%rsp), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L103:
	movq	camlExample@GOTPCREL(%rip), %rbx
	movq	(%rbx), %rbx
	movq	(%rax), %rdi
	cmpq	%rbx, %rdi
	jne	.L102
	movq	8(%rax), %rax
	movq	(%rsp), %rbx
	leaq	-1(%rax,%rbx), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L102:
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
.L107:
	call	caml_call_gc@PLT
.L108:
	jmp	.L109
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_271,@function
	.size camlExample__compute_271,. - camlExample__compute_271
	.data
	.align	8
	.quad	3068
	.globl	camlExample__1
camlExample__1:
	.ascii	"Example.E"
	.space	6
	.byte	6
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L110:
	movl	$1, %edi
	call	caml_fresh_oo_id@PLT
	call	caml_alloc2@PLT
.L111:
	leaq	8(%r15), %rbx
	movq	$2296, -8(%rbx)
	movq	camlExample__1@GOTPCREL(%rip), %rdi
	movq	%rdi, (%rbx)
	movq	%rax, 8(%rbx)
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	%rbx, (%rax)
	movq	camlExample__3@GOTPCREL(%rip), %rbx
	movq	%rbx, 8(%rax)
	movq	camlExample__2@GOTPCREL(%rip), %rbx
	movq	%rbx, 16(%rax)
	movl	$1, %eax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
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
	.quad	.L111
	.word	18
	.word	1
	.word	1
	.byte	1
	.byte	1
	.align	8
	.quad	.L108
	.word	34
	.word	2
	.word	1
	.word	16
	.byte	1
	.byte	1
	.align	8
	.quad	.L106
	.word	33
	.word	1
	.word	16
	.align	4
	.long	(.L112 - .) + 0
	.align	8
	.align	4
.L112:
	.long	(.L114 - .) + -1610612736
	.long	12784
.L113:
	.ascii	"example.ml\0"
	.align	4
.L114:
	.long	(.L113 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
