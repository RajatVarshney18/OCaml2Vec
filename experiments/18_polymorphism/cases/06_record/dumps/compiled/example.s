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
	.quad	camlExample__unbox_269
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_272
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
	.globl	camlExample__unbox_269
camlExample__unbox_269:
	.cfi_startproc
.L100:
	movq	(%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__unbox_269,@function
	.size camlExample__unbox_269,. - camlExample__unbox_269
	.text
	.align	16
	.globl	camlExample__compute_272
camlExample__compute_272:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L101:
	movq	%rax, (%rsp)
	subq	$40, %r15
	cmpq	(%r14), %r15
	jb	.L102
.L104:
	leaq	8(%r15), %rdi
	addq	$16, %rdi
	movq	$2048, -8(%rdi)
	movq	%rax, (%rdi)
	movq	%rbx, 8(%rdi)
	leaq	-16(%rdi), %rax
	movq	$1024, -8(%rax)
	movq	%rdi, (%rax)
	call	camlExample__unbox_269@PLT
.L105:
	addq	$8, %rax
	movq	(%rax), %rax
	movq	%rax, 8(%rsp)
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L106
.L108:
	leaq	8(%r15), %rax
	movq	$1024, -8(%rax)
	movq	(%rsp), %rbx
	movq	%rbx, (%rax)
	call	camlExample__unbox_269@PLT
.L109:
	movq	8(%rsp), %rbx
	subq	%rbx, %rax
	incq	%rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
.L106:
	call	caml_call_gc@PLT
.L107:
	jmp	.L108
.L102:
	call	caml_call_gc@PLT
.L103:
	jmp	.L104
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_272,@function
	.size camlExample__compute_272,. - camlExample__compute_272
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L110:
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
	.quad	4
	.quad	.L109
	.word	33
	.word	1
	.word	8
	.align	4
	.long	(.L111 - .) + 0
	.align	8
	.quad	.L107
	.word	34
	.word	2
	.word	0
	.word	8
	.byte	1
	.byte	0
	.align	8
	.quad	.L105
	.word	33
	.word	1
	.word	0
	.align	4
	.long	(.L112 - .) + 0
	.align	8
	.quad	.L103
	.word	34
	.word	3
	.word	0
	.word	1
	.word	3
	.byte	2
	.byte	0
	.byte	1
	.align	8
	.align	4
.L111:
	.long	(.L114 - .) + -2080374784
	.long	12576
	.align	4
.L112:
	.long	(.L114 - .) + -201326592
	.long	12928
.L113:
	.ascii	"example.ml\0"
	.align	4
.L114:
	.long	(.L113 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
