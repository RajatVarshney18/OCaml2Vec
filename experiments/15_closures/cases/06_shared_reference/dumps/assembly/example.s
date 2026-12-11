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
	.quad	camlExample__apply_267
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
	.globl	camlExample__apply_267
camlExample__apply_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	movq	%rax, %rdi
	movq	%rbx, %rax
	cmpq	(%r14), %r15
	jbe	.L101
.L102:
	movq	(%rdi), %rsi
	movq	%rdi, %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	*%rsi
	.cfi_adjust_cfa_offset 8
.L101:
	call	caml_call_gc@PLT
.L103:
	jmp	.L102
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__apply_267,@function
	.size camlExample__apply_267,. - camlExample__apply_267
	.text
	.align	16
	.globl	camlExample__compute_271
camlExample__compute_271:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L104:
	movq	%rax, 8(%rsp)
	subq	$48, %r15
	cmpq	(%r14), %r15
	jb	.L105
.L107:
	leaq	8(%r15), %rdi
	addq	$32, %rdi
	movq	$1024, -8(%rdi)
	movq	%rax, (%rdi)
	leaq	-32(%rdi), %rax
	movq	%rax, (%rsp)
	movq	$3319, -8(%rax)
	movq	camlExample__f_276@GOTPCREL(%rip), %rsi
	movq	%rsi, (%rax)
	movabsq	$72057594037927941, %rsi
	movq	%rsi, 8(%rax)
	movq	%rdi, 16(%rax)
	call	camlExample__apply_267@PLT
.L108:
	movq	%rax, 16(%rsp)
	movq	(%rsp), %rax
	movq	8(%rsp), %rbx
	call	camlExample__apply_267@PLT
.L109:
	movq	16(%rsp), %rbx
	leaq	-1(%rbx,%rax), %rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
.L105:
	call	caml_call_gc@PLT
.L106:
	jmp	.L107
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_271,@function
	.size camlExample__compute_271,. - camlExample__compute_271
	.text
	.align	16
	.globl	camlExample__f_276
camlExample__f_276:
	.cfi_startproc
.L110:
	movq	16(%rbx), %rbx
	movq	(%rbx), %rdi
	leaq	-1(%rdi,%rax), %rax
	movq	%rax, (%rbx)
	movq	(%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__f_276,@function
	.size camlExample__f_276,. - camlExample__f_276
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
	.quad	4
	.quad	.L109
	.word	33
	.word	1
	.word	16
	.align	4
	.long	(.L112 - .) + 0
	.align	8
	.quad	.L108
	.word	33
	.word	2
	.word	0
	.word	8
	.align	4
	.long	(.L113 - .) + 0
	.align	8
	.quad	.L106
	.word	34
	.word	3
	.word	1
	.word	3
	.word	8
	.byte	2
	.byte	2
	.byte	0
	.align	8
	.quad	.L103
	.word	18
	.word	2
	.word	1
	.word	5
	.byte	0
	.align	8
	.align	4
.L113:
	.long	(.L115 - .) + 1275068416
	.long	16544
	.align	4
.L112:
	.long	(.L115 - .) + -1610612736
	.long	16880
.L114:
	.ascii	"example.ml\0"
	.align	4
.L115:
	.long	(.L114 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
