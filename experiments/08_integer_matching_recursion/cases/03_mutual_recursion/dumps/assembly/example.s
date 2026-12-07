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
	.quad	6135
camlExample__2:
	.quad	camlExample__even_267
	.quad	0x10000000000000b
	.quad	3321
	.quad	camlExample__odd_268
	.quad	0x100000000000005
	.data
	.align	8
	.quad	3063
camlExample__1:
	.quad	camlExample__compute_273
	.quad	0x100000000000005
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
	.globl	camlExample__even_267
camlExample__even_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L101:
	cmpq	(%r14), %r15
	jbe	.L102
.L103:
	cmpq	$1, %rax
	je	.L100
	addq	$-2, %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__odd_268@PLT
	.cfi_adjust_cfa_offset 8
	.align	4
.L100:
	movl	$3, %eax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L102:
	call	caml_call_gc@PLT
.L104:
	jmp	.L103
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__even_267,@function
	.size camlExample__even_267,. - camlExample__even_267
	.text
	.align	16
	.globl	camlExample__odd_268
camlExample__odd_268:
	.cfi_startproc
.L106:
	cmpq	$1, %rax
	je	.L105
	addq	$-2, %rax
	jmp	camlExample__even_267@PLT
	.align	4
.L105:
	movl	$1, %eax
	ret
	.cfi_endproc
	.type camlExample__odd_268,@function
	.size camlExample__odd_268,. - camlExample__odd_268
	.text
	.align	16
	.globl	camlExample__compute_273
camlExample__compute_273:
	.cfi_startproc
.L107:
	jmp	camlExample__even_267@PLT
	.cfi_endproc
	.type camlExample__compute_273,@function
	.size camlExample__compute_273,. - camlExample__compute_273
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L108:
	movq	camlExample__2@GOTPCREL(%rip), %rax
	movq	camlExample@GOTPCREL(%rip), %rbx
	movq	%rax, (%rbx)
	addq	$24, %rax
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
	.quad	1
	.quad	.L104
	.word	18
	.word	1
	.word	1
	.byte	0
	.align	8
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
