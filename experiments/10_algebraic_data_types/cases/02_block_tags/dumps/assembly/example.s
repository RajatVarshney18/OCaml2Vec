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
	.quad	camlExample__compute_271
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
	.globl	camlExample__compute_271
camlExample__compute_271:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L102:
	movq	%rax, %rdi
	cmpq	$1, %rdi
	jge	.L101
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L103
.L105:
	leaq	8(%r15), %rax
	movq	$1024, -8(%rax)
	movq	%rdi, (%rax)
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L101:
	cmpq	$1, %rbx
	jge	.L100
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L106
.L108:
	leaq	8(%r15), %rax
	movq	$2049, -8(%rax)
	movq	%rdi, (%rax)
	movq	%rbx, 8(%rax)
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L100:
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L109
.L111:
	leaq	8(%r15), %rax
	movq	$1026, -8(%rax)
	movq	%rbx, (%rax)
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L109:
	call	caml_call_gc@PLT
.L110:
	jmp	.L111
.L106:
	call	caml_call_gc@PLT
.L107:
	jmp	.L108
.L103:
	call	caml_call_gc@PLT
.L104:
	jmp	.L105
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_271,@function
	.size camlExample__compute_271,. - camlExample__compute_271
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L112:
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
	.quad	3
	.quad	.L110
	.word	18
	.word	1
	.word	3
	.byte	1
	.byte	0
	.align	8
	.quad	.L107
	.word	18
	.word	2
	.word	3
	.word	5
	.byte	1
	.byte	1
	.align	8
	.quad	.L104
	.word	18
	.word	1
	.word	5
	.byte	1
	.byte	0
	.align	8
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
