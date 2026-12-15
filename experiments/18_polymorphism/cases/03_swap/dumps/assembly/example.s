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
	.quad	camlExample__swap_267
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
	.globl	camlExample__swap_267
camlExample__swap_267:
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
	movq	8(%rax), %rdi
	movq	%rdi, (%rbx)
	movq	(%rax), %rax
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
	.type camlExample__swap_267,@function
	.size camlExample__swap_267,. - camlExample__swap_267
	.text
	.align	16
	.globl	camlExample__compute_272
camlExample__compute_272:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L105:
	movq	%rax, (%rsp)
	movq	%rbx, 8(%rsp)
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L106
.L108:
	leaq	8(%r15), %rdi
	movq	$2048, -8(%rdi)
	movq	%rax, (%rdi)
	cmpq	%rbx, %rax
	setl	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	movq	%rax, 8(%rdi)
	movq	%rdi, %rax
	call	camlExample__swap_267@PLT
.L109:
	movq	%rax, 16(%rsp)
	subq	$48, %r15
	cmpq	(%r14), %r15
	jb	.L110
.L112:
	leaq	8(%r15), %rbx
	addq	$24, %rbx
	movq	$2048, -8(%rbx)
	movq	(%rsp), %rax
	movq	%rax, (%rbx)
	movq	8(%rsp), %rdi
	movq	%rdi, 8(%rbx)
	leaq	-24(%rbx), %rax
	movq	$2048, -8(%rax)
	movq	%rbx, (%rax)
	movq	%rdi, 8(%rax)
	call	camlExample__swap_267@PLT
.L113:
	movq	16(%rsp), %rdi
	movq	(%rdi), %rbx
	cmpq	$1, %rbx
	je	.L104
	movq	(%rax), %rbx
	movq	8(%rdi), %rax
	subq	%rbx, %rax
	incq	%rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.align	4
.L104:
	movq	8(%rax), %rax
	movq	8(%rax), %rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
.L110:
	call	caml_call_gc@PLT
.L111:
	jmp	.L112
.L106:
	call	caml_call_gc@PLT
.L107:
	jmp	.L108
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_272,@function
	.size camlExample__compute_272,. - camlExample__compute_272
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L114:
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
	.quad	5
	.quad	.L113
	.word	33
	.word	1
	.word	16
	.align	4
	.long	(.L115 - .) + 0
	.align	8
	.quad	.L111
	.word	34
	.word	3
	.word	0
	.word	8
	.word	16
	.byte	2
	.byte	1
	.byte	1
	.align	8
	.quad	.L109
	.word	33
	.word	2
	.word	0
	.word	8
	.align	4
	.long	(.L116 - .) + 0
	.align	8
	.quad	.L107
	.word	34
	.word	4
	.word	0
	.word	1
	.word	3
	.word	8
	.byte	1
	.byte	1
	.align	8
	.quad	.L102
	.word	18
	.word	1
	.word	1
	.byte	1
	.byte	1
	.align	8
	.align	4
.L115:
	.long	(.L118 - .) + 2080374784
	.long	16640
	.align	4
.L116:
	.long	(.L118 - .) + 2080374784
	.long	12544
.L117:
	.ascii	"example.ml\0"
	.align	4
.L118:
	.long	(.L117 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
