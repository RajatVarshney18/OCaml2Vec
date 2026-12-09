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
	.quad	camlExample__read_272
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_278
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
	.globl	camlExample__read_272
camlExample__read_272:
	.cfi_startproc
.L101:
	movzbq	-8(%rax), %rbx
	testq	%rbx, %rbx
	je	.L100
	movq	(%rax), %rax
	ret
	.align	4
.L100:
	movq	8(%rax), %rbx
	movq	(%rax), %rax
	leaq	-1(%rax,%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__read_272,@function
	.size camlExample__read_272,. - camlExample__read_272
	.text
	.align	16
	.globl	camlExample__compute_278
camlExample__compute_278:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L104:
	cmpq	$1, %rax
	jge	.L103
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L105
.L107:
	leaq	8(%r15), %rax
	movq	$1025, -8(%rax)
	movq	%rbx, (%rax)
	jmp	.L102
	.align	4
.L103:
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L108
.L110:
	leaq	8(%r15), %rdi
	movq	$2048, -8(%rdi)
	movq	%rax, (%rdi)
	movq	%rbx, 8(%rdi)
	movq	%rdi, %rax
.L102:
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__read_272@PLT
	.cfi_adjust_cfa_offset 8
.L108:
	call	caml_call_gc@PLT
.L109:
	jmp	.L110
.L105:
	call	caml_call_gc@PLT
.L106:
	jmp	.L107
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_278,@function
	.size camlExample__compute_278,. - camlExample__compute_278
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
	.quad	2
	.quad	.L109
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	1
	.byte	1
	.align	8
	.quad	.L106
	.word	18
	.word	1
	.word	3
	.byte	1
	.byte	0
	.align	8
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
