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
	.quad	camlExample__run_267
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
	.globl	camlExample__run_267
camlExample__run_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	movq	%rax, %rdi
	movq	%rbx, %rax
	movq	(%rdi), %rsi
	movq	%rdi, %rbx
	call	*%rsi
.L101:
	movl	$1, %eax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__run_267,@function
	.size camlExample__run_267,. - camlExample__run_267
	.text
	.align	16
	.globl	camlExample__compute_271
camlExample__compute_271:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L102:
	subq	$48, %r15
	cmpq	(%r14), %r15
	jb	.L103
.L105:
	leaq	8(%r15), %rdi
	addq	$32, %rdi
	movq	%rdi, (%rsp)
	movq	$1024, -8(%rdi)
	movq	%rax, (%rdi)
	leaq	-32(%rdi), %rax
	movq	$3319, -8(%rax)
	movq	camlExample__f_276@GOTPCREL(%rip), %rsi
	movq	%rsi, (%rax)
	movabsq	$72057594037927941, %rsi
	movq	%rsi, 8(%rax)
	movq	%rdi, 16(%rax)
	call	camlExample__run_267@PLT
.L106:
	movq	(%rsp), %rax
	movq	(%rax), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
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
	.globl	camlExample__f_276
camlExample__f_276:
	.cfi_startproc
.L107:
	movq	16(%rbx), %rbx
	movq	(%rbx), %rdi
	leaq	-1(%rdi,%rax), %rax
	movq	%rax, (%rbx)
	movl	$1, %eax
	ret
	.cfi_endproc
	.type camlExample__f_276,@function
	.size camlExample__f_276,. - camlExample__f_276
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
	.quad	.L106
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L109 - .) + 0
	.align	8
	.quad	.L104
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	2
	.byte	2
	.byte	0
	.align	8
	.quad	.L101
	.word	17
	.word	0
	.align	4
	.long	(.L110 - .) + 0
	.align	8
	.align	4
.L110:
	.long	(.L112 - .) + -2147483648
	.long	4560
	.align	4
.L109:
	.long	(.L113 - .) + 603979776
	.long	16416
.L111:
	.ascii	"example.ml\0"
	.align	4
.L113:
	.long	(.L111 - .) + 0
	.ascii	"Example.compute\0"
	.align	4
.L112:
	.long	(.L111 - .) + 0
	.ascii	"Example.run\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
