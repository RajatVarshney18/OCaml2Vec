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
	.quad	camlExample__identity_267
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_270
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
	.globl	camlExample__identity_267
camlExample__identity_267:
	.cfi_startproc
.L100:
	ret
	.cfi_endproc
	.type camlExample__identity_267,@function
	.size camlExample__identity_267,. - camlExample__identity_267
	.text
	.align	16
	.globl	camlExample__compute_270
camlExample__compute_270:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L102:
	movq	%rbx, 8(%rsp)
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L103
.L105:
	leaq	8(%r15), %rbx
	movq	$1024, -8(%rbx)
	movq	%rax, (%rbx)
	movq	%rbx, %rax
	call	camlExample__identity_267@PLT
.L106:
	testb	$1, %al
	je	.L101
	movq	8(%rsp), %rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.align	4
.L101:
	movq	%rax, (%rsp)
	movq	8(%rsp), %rax
	call	camlExample__identity_267@PLT
.L107:
	movq	%rax, %rbx
	movq	(%rsp), %rax
	movq	(%rax), %rax
	subq	%rbx, %rax
	incq	%rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
.L103:
	call	caml_call_gc@PLT
.L104:
	jmp	.L105
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_270,@function
	.size camlExample__compute_270,. - camlExample__compute_270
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
	.quad	3
	.quad	.L107
	.word	33
	.word	1
	.word	0
	.align	4
	.long	(.L109 - .) + 0
	.align	8
	.quad	.L106
	.word	33
	.word	1
	.word	8
	.align	4
	.long	(.L110 - .) + 0
	.align	8
	.quad	.L104
	.word	34
	.word	2
	.word	1
	.word	8
	.byte	1
	.byte	0
	.align	8
	.align	4
.L110:
	.long	(.L112 - .) + 1811939328
	.long	16544
	.align	4
.L109:
	.long	(.L112 - .) + -872415232
	.long	21136
.L111:
	.ascii	"example.ml\0"
	.align	4
.L112:
	.long	(.L111 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
