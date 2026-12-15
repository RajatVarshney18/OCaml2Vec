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
	.quad	camlExample__count_270
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_274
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
	.globl	camlExample__count_270
camlExample__count_270:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L101:
	movzbq	-8(%rax), %rbx
	testq	%rbx, %rbx
	je	.L100
	movq	%rax, (%rsp)
	movq	8(%rax), %rax
	call	camlExample__count_270@PLT
.L102:
	movq	%rax, 8(%rsp)
	movq	(%rsp), %rax
	movq	(%rax), %rax
	call	camlExample__count_270@PLT
.L103:
	movq	8(%rsp), %rbx
	addq	%rbx, %rax
	decq	%rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.align	4
.L100:
	movl	$3, %eax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__count_270,@function
	.size camlExample__count_270,. - camlExample__count_270
	.text
	.align	16
	.globl	camlExample__compute_274
camlExample__compute_274:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L106:
	cmpq	%rbx, %rax
	jge	.L105
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L107
.L109:
	leaq	8(%r15), %rdi
	movq	%rdi, (%rsp)
	movq	$1024, -8(%rdi)
	movq	%rax, (%rdi)
	jmp	.L104
	.align	4
.L105:
	subq	$56, %r15
	cmpq	(%r14), %r15
	jb	.L110
.L112:
	leaq	8(%r15), %rsi
	addq	$40, %rsi
	movq	$1024, -8(%rsi)
	movq	%rbx, (%rsi)
	leaq	-16(%rsi), %rdx
	movq	$1024, -8(%rdx)
	movq	%rax, (%rdx)
	leaq	-24(%rdx), %rdi
	movq	$2049, -8(%rdi)
	movq	%rdx, (%rdi)
	movq	%rsi, 8(%rdi)
	movq	%rdi, (%rsp)
.L104:
	subq	$40, %r15
	cmpq	(%r14), %r15
	jb	.L113
.L115:
	leaq	8(%r15), %rdi
	addq	$16, %rdi
	movq	$2048, -8(%rdi)
	movq	%rax, (%rdi)
	movq	%rbx, 8(%rdi)
	leaq	-16(%rdi), %rax
	movq	$1024, -8(%rax)
	movq	%rdi, (%rax)
	call	camlExample__count_270@PLT
.L116:
	movq	%rax, 8(%rsp)
	movq	(%rsp), %rax
	call	camlExample__count_270@PLT
.L117:
	movq	8(%rsp), %rbx
	addq	%rbx, %rax
	decq	%rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
.L113:
	call	caml_call_gc@PLT
.L114:
	jmp	.L115
.L110:
	call	caml_call_gc@PLT
.L111:
	jmp	.L112
.L107:
	call	caml_call_gc@PLT
.L108:
	jmp	.L109
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_274,@function
	.size camlExample__compute_274,. - camlExample__compute_274
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L118:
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
	.quad	7
	.quad	.L117
	.word	33
	.word	1
	.word	8
	.align	4
	.long	(.L119 - .) + 0
	.align	8
	.quad	.L116
	.word	33
	.word	1
	.word	0
	.align	4
	.long	(.L120 - .) + 0
	.align	8
	.quad	.L114
	.word	34
	.word	3
	.word	0
	.word	1
	.word	3
	.byte	2
	.byte	0
	.byte	1
	.align	8
	.quad	.L111
	.word	34
	.word	2
	.word	1
	.word	3
	.byte	3
	.byte	1
	.byte	0
	.byte	0
	.align	8
	.quad	.L108
	.word	34
	.word	2
	.word	1
	.word	3
	.byte	1
	.byte	0
	.align	8
	.quad	.L103
	.word	33
	.word	1
	.word	8
	.align	4
	.long	(.L121 - .) + 0
	.align	8
	.quad	.L102
	.word	33
	.word	1
	.word	0
	.align	4
	.long	(.L122 - .) + 0
	.align	8
	.align	4
.L121:
	.long	(.L124 - .) + -268435456
	.long	9040
	.align	4
.L122:
	.long	(.L124 - .) + 402653184
	.long	9201
	.align	4
.L119:
	.long	(.L125 - .) + 603979776
	.long	20512
	.align	4
.L120:
	.long	(.L125 - .) + 2013265920
	.long	20672
.L123:
	.ascii	"example.ml\0"
	.align	4
.L124:
	.long	(.L123 - .) + 0
	.ascii	"Example.count\0"
	.align	4
.L125:
	.long	(.L123 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
