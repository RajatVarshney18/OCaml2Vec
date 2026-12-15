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
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__default_267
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
	.globl	camlExample__default_267
camlExample__default_267:
	.cfi_startproc
.L101:
	testb	$1, %bl
	je	.L100
	ret
	.align	4
.L100:
	movq	(%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__default_267,@function
	.size camlExample__default_267,. - camlExample__default_267
	.text
	.align	16
	.globl	camlExample__compute_272
camlExample__compute_272:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L106:
	movq	%rax, 16(%rsp)
	movq	%rbx, %rdi
	movq	%rdi, (%rsp)
	cmpq	$1, %rax
	jge	.L105
	movl	$1, %ebx
	jmp	.L104
	.align	4
.L105:
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L107
.L109:
	leaq	8(%r15), %rbx
	movq	$1024, -8(%rbx)
	movq	%rax, (%rbx)
.L104:
	movq	%rdi, %rax
	call	camlExample__default_267@PLT
.L110:
	movq	%rax, 8(%rsp)
	movq	(%rsp), %rdi
	cmpq	$1, %rdi
	jge	.L103
	movl	$1, %ebx
	jmp	.L102
	.align	4
.L103:
	subq	$40, %r15
	cmpq	(%r14), %r15
	jb	.L111
.L113:
	leaq	8(%r15), %rax
	addq	$16, %rax
	movq	$2048, -8(%rax)
	movq	%rdi, (%rax)
	movq	16(%rsp), %rbx
	movq	%rbx, 8(%rax)
	leaq	-16(%rax), %rbx
	movq	$1024, -8(%rbx)
	movq	%rax, (%rbx)
.L102:
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L114
.L116:
	leaq	8(%r15), %rax
	movq	$2048, -8(%rax)
	movq	16(%rsp), %rsi
	movq	%rsi, (%rax)
	movq	%rdi, 8(%rax)
	call	camlExample__default_267@PLT
.L117:
	movq	(%rax), %rbx
	movq	8(%rsp), %rax
	subq	%rbx, %rax
	incq	%rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
.L114:
	call	caml_call_gc@PLT
.L115:
	jmp	.L116
.L111:
	call	caml_call_gc@PLT
.L112:
	jmp	.L113
.L107:
	call	caml_call_gc@PLT
.L108:
	jmp	.L109
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_272,@function
	.size camlExample__compute_272,. - camlExample__compute_272
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L118:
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
	.quad	.L117
	.word	33
	.word	1
	.word	8
	.align	4
	.long	(.L119 - .) + 0
	.align	8
	.quad	.L115
	.word	34
	.word	4
	.word	3
	.word	5
	.word	8
	.word	16
	.byte	1
	.byte	1
	.align	8
	.quad	.L112
	.word	34
	.word	3
	.word	5
	.word	8
	.word	16
	.byte	2
	.byte	0
	.byte	1
	.align	8
	.quad	.L110
	.word	33
	.word	2
	.word	0
	.word	16
	.align	4
	.long	(.L120 - .) + 0
	.align	8
	.quad	.L108
	.word	34
	.word	4
	.word	0
	.word	1
	.word	5
	.word	16
	.byte	1
	.byte	0
	.align	8
	.align	4
.L120:
	.long	(.L122 - .) + -805306368
	.long	12448
	.align	4
.L119:
	.long	(.L122 - .) + -268435456
	.long	16544
.L121:
	.ascii	"example.ml\0"
	.align	4
.L122:
	.long	(.L121 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
