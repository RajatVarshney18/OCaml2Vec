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
camlExample__4:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__add_267
	.data
	.align	8
	.quad	4087
camlExample__3:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__sub_271
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__apply_275
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_279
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
	.globl	camlExample__add_267
camlExample__add_267:
	.cfi_startproc
.L100:
	leaq	-1(%rax,%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__add_267,@function
	.size camlExample__add_267,. - camlExample__add_267
	.text
	.align	16
	.globl	camlExample__sub_271
camlExample__sub_271:
	.cfi_startproc
.L101:
	subq	%rbx, %rax
	incq	%rax
	ret
	.cfi_endproc
	.type camlExample__sub_271,@function
	.size camlExample__sub_271,. - camlExample__sub_271
	.text
	.align	16
	.globl	camlExample__apply_275
camlExample__apply_275:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L102:
	movq	%rax, %rdi
	movq	%rbx, %rax
	cmpq	(%r14), %r15
	jbe	.L103
.L104:
	movq	(%rdi), %rsi
	movq	%rdi, %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	*%rsi
	.cfi_adjust_cfa_offset 8
.L103:
	call	caml_call_gc@PLT
.L105:
	jmp	.L104
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__apply_275,@function
	.size camlExample__apply_275,. - camlExample__apply_275
	.text
	.align	16
	.globl	camlExample__compute_279
camlExample__compute_279:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L108:
	movq	%rax, %rdi
	movq	%rbx, (%rsp)
	cmpq	$1, %rdi
	jge	.L107
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	(%rax), %rax
	jmp	.L106
	.align	4
.L107:
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	8(%rax), %rax
.L106:
	movq	%rdi, %rbx
	call	camlExample__apply_275@PLT
.L109:
	movq	(%rsp), %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__apply_275@PLT
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_279,@function
	.size camlExample__compute_279,. - camlExample__compute_279
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L110:
	movq	camlExample__4@GOTPCREL(%rip), %rax
	movq	camlExample@GOTPCREL(%rip), %rbx
	movq	%rax, (%rbx)
	movq	camlExample__3@GOTPCREL(%rip), %rax
	movq	%rax, 8(%rbx)
	movq	camlExample__2@GOTPCREL(%rip), %rax
	movq	%rax, 16(%rbx)
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	%rax, 24(%rbx)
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
	.quad	.L109
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L111 - .) + 0
	.align	8
	.quad	.L105
	.word	18
	.word	2
	.word	1
	.word	5
	.byte	0
	.align	8
	.align	4
.L111:
	.long	(.L113 - .) + 603979776
	.long	17377
.L112:
	.ascii	"example.ml\0"
	.align	4
.L113:
	.long	(.L112 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
