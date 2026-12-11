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
	.quad	camlExample__make_267
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__apply_273
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_277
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
	.globl	camlExample__make_267
camlExample__make_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	addq	$2, %rax
	subq	$32, %r15
	cmpq	(%r14), %r15
	jb	.L101
.L103:
	leaq	8(%r15), %rbx
	movq	$3319, -8(%rbx)
	movq	camlExample__f_271@GOTPCREL(%rip), %rdi
	movq	%rdi, (%rbx)
	movabsq	$72057594037927941, %rdi
	movq	%rdi, 8(%rbx)
	movq	%rax, 16(%rbx)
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
	.type camlExample__make_267,@function
	.size camlExample__make_267,. - camlExample__make_267
	.text
	.align	16
	.globl	camlExample__f_271
camlExample__f_271:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L105:
	cmpq	$1, %rax
	jne	.L104
	movq	16(%rbx), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L104:
	addq	$-2, %rax
	call	camlExample__f_271@PLT
.L106:
	addq	$2, %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__f_271,@function
	.size camlExample__f_271,. - camlExample__f_271
	.text
	.align	16
	.globl	camlExample__apply_273
camlExample__apply_273:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L107:
	movq	%rax, %rdi
	movq	%rbx, %rax
	cmpq	(%r14), %r15
	jbe	.L108
.L109:
	movq	(%rdi), %rsi
	movq	%rdi, %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	*%rsi
	.cfi_adjust_cfa_offset 8
.L108:
	call	caml_call_gc@PLT
.L110:
	jmp	.L109
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__apply_273,@function
	.size camlExample__apply_273,. - camlExample__apply_273
	.text
	.align	16
	.globl	camlExample__compute_277
camlExample__compute_277:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L111:
	movq	%rbx, (%rsp)
	call	camlExample__make_267@PLT
.L112:
	movl	$7, %ebx
	call	camlExample__apply_273@PLT
.L113:
	movq	(%rsp), %rbx
	addq	%rbx, %rax
	decq	%rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_277,@function
	.size camlExample__compute_277,. - camlExample__compute_277
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L114:
	movq	camlExample__3@GOTPCREL(%rip), %rax
	movq	camlExample@GOTPCREL(%rip), %rbx
	movq	%rax, (%rbx)
	movq	camlExample__2@GOTPCREL(%rip), %rax
	movq	%rax, 8(%rbx)
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	%rax, 16(%rbx)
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
	.quad	5
	.quad	.L113
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L115 - .) + 0
	.align	8
	.quad	.L112
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L116 - .) + 0
	.align	8
	.quad	.L110
	.word	18
	.word	2
	.word	1
	.word	5
	.byte	0
	.align	8
	.quad	.L106
	.word	17
	.word	0
	.align	4
	.long	(.L117 - .) + 0
	.align	8
	.quad	.L102
	.word	18
	.word	0
	.byte	1
	.byte	2
	.align	8
	.align	4
.L115:
	.long	(.L119 - .) + -2013265920
	.long	20768
	.align	4
.L116:
	.long	(.L119 - .) + -2147483648
	.long	20864
	.align	4
.L117:
	.long	(.L120 - .) + -738197504
	.long	13024
.L118:
	.ascii	"example.ml\0"
	.align	4
.L120:
	.long	(.L118 - .) + 0
	.ascii	"Example.make.f\0"
	.align	4
.L119:
	.long	(.L118 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
