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
	.quad	camlExample__compute_281
	.data
	.align	8
	.quad	3063
camlExample__2:
	.quad	camlExample__read_273
	.quad	0x100000000000005
	.data
	.align	8
	.quad	3063
camlExample__1:
	.quad	camlExample__make_270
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
	.globl	camlExample__make_270
camlExample__make_270:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L101:
	cmpq	$1, %rax
	jge	.L100
	movl	$1, %eax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L100:
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L102
.L104:
	leaq	8(%r15), %rbx
	movq	$1024, -8(%rbx)
	movq	%rax, (%rbx)
	movq	%rbx, %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L102:
	call	caml_call_gc@PLT
.L103:
	jmp	.L104
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__make_270,@function
	.size camlExample__make_270,. - camlExample__make_270
	.text
	.align	16
	.globl	camlExample__read_273
camlExample__read_273:
	.cfi_startproc
.L106:
	testb	$1, %al
	je	.L105
	movl	$1, %eax
	ret
	.align	4
.L105:
	movq	(%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__read_273,@function
	.size camlExample__read_273,. - camlExample__read_273
	.text
	.align	16
	.globl	camlExample__compute_281
camlExample__compute_281:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L107:
	movq	%rbx, (%rsp)
	call	camlExample__make_270@PLT
.L108:
	call	camlExample__read_273@PLT
.L109:
	movq	(%rsp), %rbx
	addq	%rbx, %rax
	decq	%rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_281,@function
	.size camlExample__compute_281,. - camlExample__compute_281
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L110:
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	camlExample__2@GOTPCREL(%rip), %rbx
	call	caml_alloc2@PLT
.L111:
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
	.quad	.L111
	.word	18
	.word	0
	.byte	1
	.byte	1
	.align	8
	.quad	.L109
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L112 - .) + 0
	.align	8
	.quad	.L108
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L113 - .) + 0
	.align	8
	.quad	.L103
	.word	18
	.word	1
	.word	1
	.byte	1
	.byte	0
	.align	8
	.align	4
.L112:
	.long	(.L115 - .) + -1677721600
	.long	45344
	.align	4
.L113:
	.long	(.L115 - .) + -1677721600
	.long	45488
.L114:
	.ascii	"example.ml\0"
	.align	4
.L115:
	.long	(.L114 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
