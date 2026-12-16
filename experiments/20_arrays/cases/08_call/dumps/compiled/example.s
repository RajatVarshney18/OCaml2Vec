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
	.quad	caml_curry3
	.quad	0x300000000000007
	.quad	camlExample__set_267
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_319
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
	.globl	camlExample__set_267
camlExample__set_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	movq	-8(%rax), %rsi
	shrq	$9, %rsi
	cmpq	%rbx, %rsi
	jbe	.L101
	movq	%rdi, -4(%rax,%rbx,4)
	movl	$1, %eax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L101:
	call	caml_ml_array_bound_error@PLT
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__set_267,@function
	.size camlExample__set_267,. - camlExample__set_267
	.text
	.align	16
	.globl	camlExample__compute_319
camlExample__compute_319:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L102:
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L103
.L105:
	leaq	8(%r15), %rsi
	movq	%rsi, (%rsp)
	movq	$2048, -8(%rsi)
	movq	%rax, (%rsi)
	addq	$2, %rax
	movq	%rax, 8(%rsi)
	movl	$15, %edi
	movq	%rsi, %rax
	call	camlExample__set_267@PLT
.L106:
	movq	(%rsp), %rdi
	movq	-8(%rdi), %rax
	cmpq	$2047, %rax
	jbe	.L107
	movq	8(%rdi), %rbx
	cmpq	$1023, %rax
	jbe	.L107
	movq	(%rdi), %rax
	subq	%rbx, %rax
	incq	%rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L103:
	call	caml_call_gc@PLT
.L104:
	jmp	.L105
.L107:
	call	caml_ml_array_bound_error@PLT
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_319,@function
	.size camlExample__compute_319,. - camlExample__compute_319
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L108:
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
	.quad	.L106
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L109 - .) + 0
	.align	8
	.quad	.L104
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	1
	.byte	1
	.align	8
	.align	4
.L109:
	.long	(.L111 - .) + -872415232
	.long	8864
.L110:
	.ascii	"example.ml\0"
	.align	4
.L111:
	.long	(.L110 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
