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
camlExample__3:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_278
	.data
	.align	8
	.quad	3063
camlExample__2:
	.quad	camlExample__read_271
	.quad	0x100000000000005
	.data
	.align	8
	.quad	3063
camlExample__1:
	.quad	camlExample__make_268
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4864
	.globl	camlExample
camlExample:
	.quad	1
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
	.globl	camlExample__make_268
camlExample__make_268:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L101
.L103:
	leaq	8(%r15), %rbx
	movq	$2048, -8(%rbx)
	movq	$1, (%rbx)
	movq	%rax, 8(%rbx)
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
	.type camlExample__make_268,@function
	.size camlExample__make_268,. - camlExample__make_268
	.text
	.align	16
	.globl	camlExample__read_271
camlExample__read_271:
	.cfi_startproc
.L104:
	movq	8(%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__read_271,@function
	.size camlExample__read_271,. - camlExample__read_271
	.text
	.align	16
	.globl	camlExample__compute_278
camlExample__compute_278:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L105:
	movq	%rbx, (%rsp)
	call	camlExample__make_268@PLT
.L106:
	call	camlExample__read_271@PLT
.L107:
	movq	(%rsp), %rbx
	addq	%rbx, %rax
	decq	%rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_278,@function
	.size camlExample__compute_278,. - camlExample__compute_278
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L108:
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	camlExample__2@GOTPCREL(%rip), %rbx
	call	caml_alloc2@PLT
.L109:
	leaq	8(%r15), %rdi
	movq	$2048, -8(%rdi)
	movq	%rax, (%rdi)
	movq	%rbx, 8(%rdi)
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	%rdi, (%rax)
	movq	camlExample__3@GOTPCREL(%rip), %rbx
	movq	%rbx, 8(%rax)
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
	.quad	4
	.quad	.L109
	.word	18
	.word	0
	.byte	1
	.byte	1
	.align	8
	.quad	.L107
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L110 - .) + 0
	.align	8
	.quad	.L106
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L111 - .) + 0
	.align	8
	.quad	.L102
	.word	18
	.word	1
	.word	1
	.byte	1
	.byte	1
	.align	8
	.align	4
.L111:
	.long	(.L113 - .) + -1677721600
	.long	45488
	.align	4
.L110:
	.long	(.L113 - .) + -1677721600
	.long	45344
.L112:
	.ascii	"example.ml\0"
	.align	4
.L113:
	.long	(.L112 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
