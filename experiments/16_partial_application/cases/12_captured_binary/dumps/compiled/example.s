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
	.quad	camlExample__make_267
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_273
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
	.globl	camlExample__make_267
camlExample__make_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	addq	$2, %rax
	subq	$40, %r15
	cmpq	(%r14), %r15
	jb	.L101
.L103:
	leaq	8(%r15), %rbx
	movq	$4343, -8(%rbx)
	movq	caml_curry2@GOTPCREL(%rip), %rdi
	movq	%rdi, (%rbx)
	movabsq	$144115188075855879, %rdi
	movq	%rdi, 8(%rbx)
	movq	camlExample__fun_281@GOTPCREL(%rip), %rdi
	movq	%rdi, 16(%rbx)
	movq	%rax, 24(%rbx)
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
	.type camlExample__make_267,@function
	.size camlExample__make_267,. - camlExample__make_267
	.text
	.align	16
	.globl	camlExample__fun_281
camlExample__fun_281:
	.cfi_startproc
.L104:
	movq	24(%rdi), %rdi
	addq	%rax, %rdi
	leaq	-2(%rdi,%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__fun_281,@function
	.size camlExample__fun_281,. - camlExample__fun_281
	.text
	.align	16
	.globl	camlExample__compute_273
camlExample__compute_273:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L105:
	movq	%rbx, (%rsp)
	call	camlExample__make_267@PLT
.L106:
	movq	24(%rax), %rax
	movq	(%rsp), %rbx
	addq	%rbx, %rax
	leaq	-2(%rax,%rbx), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_273,@function
	.size camlExample__compute_273,. - camlExample__compute_273
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L107:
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
	.quad	.L106
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L108 - .) + 0
	.align	8
	.quad	.L102
	.word	18
	.word	0
	.byte	1
	.byte	3
	.align	8
	.align	4
.L108:
	.long	(.L110 - .) + -2147483648
	.long	12704
.L109:
	.ascii	"example.ml\0"
	.align	4
.L110:
	.long	(.L109 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
