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
	.quad	camlExample__positives_267
	.quad	0x100000000000005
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
	.globl	camlExample__positives_267
camlExample__positives_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L102:
	cmpq	(%r14), %r15
	jbe	.L103
.L104:
	testb	$1, %al
	je	.L101
	movl	$1, %eax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L101:
	movq	8(%rax), %rbx
	movq	(%rax), %rax
	cmpq	$1, %rax
	jle	.L100
	movq	%rax, (%rsp)
	movq	%rbx, %rax
	call	camlExample__positives_267@PLT
.L106:
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L107
.L109:
	leaq	8(%r15), %rbx
	movq	$2048, -8(%rbx)
	movq	(%rsp), %rdi
	movq	%rdi, (%rbx)
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L100:
	movq	%rbx, %rax
	jmp	.L102
.L107:
	call	caml_call_gc@PLT
.L108:
	jmp	.L109
.L103:
	call	caml_call_gc@PLT
.L105:
	jmp	.L104
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__positives_267,@function
	.size camlExample__positives_267,. - camlExample__positives_267
	.text
	.align	16
	.globl	camlExample__compute_271
camlExample__compute_271:
	.cfi_startproc
.L110:
	movq	%rbx, %rax
	jmp	camlExample__positives_267@PLT
	.cfi_endproc
	.type camlExample__compute_271,@function
	.size camlExample__compute_271,. - camlExample__compute_271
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
	.quad	3
	.quad	.L108
	.word	18
	.word	2
	.word	0
	.word	1
	.byte	1
	.byte	1
	.align	8
	.quad	.L106
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L112 - .) + 0
	.align	8
	.quad	.L105
	.word	18
	.word	1
	.word	1
	.byte	0
	.align	8
	.align	4
.L112:
	.long	(.L114 - .) + -335544320
	.long	13008
.L113:
	.ascii	"example.ml\0"
	.align	4
.L114:
	.long	(.L113 - .) + 0
	.ascii	"Example.positives\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
