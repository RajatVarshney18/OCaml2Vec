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
	.quad	camlExample__apply_267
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
	.globl	camlExample__apply_267
camlExample__apply_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	movq	%rax, %rdi
	movq	%rbx, %rax
	cmpq	(%r14), %r15
	jbe	.L101
.L102:
	movq	(%rdi), %rsi
	movq	%rdi, %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	*%rsi
	.cfi_adjust_cfa_offset 8
.L101:
	call	caml_call_gc@PLT
.L103:
	jmp	.L102
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__apply_267,@function
	.size camlExample__apply_267,. - camlExample__apply_267
	.text
	.align	16
	.globl	camlExample__compute_271
camlExample__compute_271:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L106:
	movq	%rax, %rdi
	cmpq	$1, %rdi
	jge	.L105
	subq	$32, %r15
	cmpq	(%r14), %r15
	jb	.L107
.L109:
	leaq	8(%r15), %rax
	movq	$3319, -8(%rax)
	movq	camlExample__fun_282@GOTPCREL(%rip), %rsi
	movq	%rsi, (%rax)
	movabsq	$72057594037927941, %rsi
	movq	%rsi, 8(%rax)
	movq	%rdi, 16(%rax)
	jmp	.L104
	.align	4
.L105:
	subq	$32, %r15
	cmpq	(%r14), %r15
	jb	.L110
.L112:
	leaq	8(%r15), %rax
	movq	$3319, -8(%rax)
	movq	camlExample__fun_285@GOTPCREL(%rip), %rsi
	movq	%rsi, (%rax)
	movabsq	$72057594037927941, %rsi
	movq	%rsi, 8(%rax)
	movq	%rdi, 16(%rax)
.L104:
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__apply_267@PLT
	.cfi_adjust_cfa_offset 8
.L110:
	call	caml_call_gc@PLT
.L111:
	jmp	.L112
.L107:
	call	caml_call_gc@PLT
.L108:
	jmp	.L109
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_271,@function
	.size camlExample__compute_271,. - camlExample__compute_271
	.text
	.align	16
	.globl	camlExample__fun_282
camlExample__fun_282:
	.cfi_startproc
.L113:
	movq	16(%rbx), %rbx
	leaq	-1(%rax,%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__fun_282,@function
	.size camlExample__fun_282,. - camlExample__fun_282
	.text
	.align	16
	.globl	camlExample__fun_285
camlExample__fun_285:
	.cfi_startproc
.L114:
	movq	16(%rbx), %rbx
	subq	%rbx, %rax
	incq	%rax
	ret
	.cfi_endproc
	.type camlExample__fun_285,@function
	.size camlExample__fun_285,. - camlExample__fun_285
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L115:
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
	.quad	3
	.quad	.L111
	.word	18
	.word	2
	.word	3
	.word	5
	.byte	1
	.byte	2
	.align	8
	.quad	.L108
	.word	18
	.word	2
	.word	3
	.word	5
	.byte	1
	.byte	2
	.align	8
	.quad	.L103
	.word	18
	.word	2
	.word	1
	.word	5
	.byte	0
	.align	8
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
