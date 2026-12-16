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
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L102:
	subq	$32, %r15
	cmpq	(%r14), %r15
	jb	.L103
.L105:
	leaq	8(%r15), %rdi
	movq	$3072, -8(%rdi)
	movq	%rax, (%rdi)
	movq	%rbx, 8(%rdi)
	subq	%rbx, %rax
	incq	%rax
	movq	%rax, 16(%rdi)
	movl	$1, %eax
	movq	-8(%rdi), %rbx
	shrq	$9, %rbx
	orq	$1, %rbx
	addq	$-2, %rbx
	cmpq	%rbx, %rax
	jg	.L100
.L101:
	movq	-8(%rdi), %rsi
	shrq	$9, %rsi
	cmpq	%rax, %rsi
	jbe	.L106
	movq	-4(%rdi,%rax,4), %rsi
	leaq	-1(%rsi,%rax), %rsi
	movq	%rsi, -4(%rdi,%rax,4)
	movq	%rax, %rsi
	addq	$2, %rax
	cmpq	%rbx, %rsi
	je	.L100
	cmpq	(%r14), %r15
	ja	.L101
	jmp	.L107
.L100:
	movq	-8(%rdi), %rax
	cmpq	$3071, %rax
	jbe	.L106
	movq	16(%rdi), %rbx
	cmpq	$2047, %rax
	jbe	.L106
	movq	8(%rdi), %rax
	leaq	-1(%rax,%rbx), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L107:
	call	caml_call_gc@PLT
.L108:
	jmp	.L101
.L103:
	call	caml_call_gc@PLT
.L104:
	jmp	.L105
.L106:
	call	caml_ml_array_bound_error@PLT
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_267,@function
	.size camlExample__compute_267,. - camlExample__compute_267
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L109:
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
	.quad	2
	.quad	.L108
	.word	18
	.word	1
	.word	5
	.byte	0
	.align	8
	.quad	.L104
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	1
	.byte	2
	.align	8
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
