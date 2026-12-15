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
	.quad	camlExample__twice_267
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
	.globl	camlExample__twice_267
camlExample__twice_267:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L100:
	movq	%rax, %rdi
	movq	%rdi, (%rsp)
	movq	%rbx, %rax
	movq	%rax, 8(%rsp)
	cmpq	(%r14), %r15
	jbe	.L101
.L102:
	movq	(%rdi), %rsi
	movq	%rdi, %rbx
	call	*%rsi
.L104:
	movq	(%rsp), %rbx
	movq	(%rbx), %rdi
	movq	8(%rsp), %rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	jmp	*%rdi
	.cfi_adjust_cfa_offset 24
.L101:
	call	caml_call_gc@PLT
.L103:
	jmp	.L102
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__twice_267,@function
	.size camlExample__twice_267,. - camlExample__twice_267
	.text
	.align	16
	.globl	camlExample__compute_271
camlExample__compute_271:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L105:
	subq	$48, %r15
	cmpq	(%r14), %r15
	jb	.L106
.L108:
	leaq	8(%r15), %rdi
	addq	$32, %rdi
	movq	%rdi, (%rsp)
	movq	$1024, -8(%rdi)
	movq	%rax, (%rdi)
	leaq	-32(%rdi), %rax
	movq	$3319, -8(%rax)
	movq	camlExample__fun_281@GOTPCREL(%rip), %rsi
	movq	%rsi, (%rax)
	movabsq	$72057594037927941, %rsi
	movq	%rsi, 8(%rax)
	movq	%rdi, 16(%rax)
	call	camlExample__twice_267@PLT
.L109:
	movq	(%rsp), %rax
	movq	(%rax), %rax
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
	.globl	camlExample__fun_281
camlExample__fun_281:
	.cfi_startproc
.L110:
	movq	16(%rbx), %rbx
	movq	(%rbx), %rdi
	leaq	-1(%rdi,%rax), %rax
	movq	%rax, (%rbx)
	movl	$1, %eax
	ret
	.cfi_endproc
	.type camlExample__fun_281,@function
	.size camlExample__fun_281,. - camlExample__fun_281
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L111:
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
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L112 - .) + 0
	.align	8
	.quad	.L107
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	2
	.byte	2
	.byte	0
	.align	8
	.quad	.L104
	.word	33
	.word	2
	.word	0
	.word	8
	.align	4
	.long	(.L113 - .) + 0
	.align	8
	.quad	.L103
	.word	34
	.word	4
	.word	0
	.word	1
	.word	5
	.word	8
	.byte	0
	.align	8
	.align	4
.L112:
	.long	(.L115 - .) + -2147483648
	.long	16416
	.align	4
.L113:
	.long	(.L116 - .) + -2013265920
	.long	4592
.L114:
	.ascii	"example.ml\0"
	.align	4
.L116:
	.long	(.L114 - .) + 0
	.ascii	"Example.twice\0"
	.align	4
.L115:
	.long	(.L114 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
