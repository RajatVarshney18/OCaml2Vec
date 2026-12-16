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
	.quad	camlExample__compute_283
	.data
	.align	8
	.quad	3063
camlExample__3:
	.quad	camlExample__read_275
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__add_271
	.data
	.align	8
	.quad	3063
camlExample__1:
	.quad	camlExample__make_268
	.quad	0x100000000000005
	.data
	.align	8
	.quad	5888
	.globl	camlExample
camlExample:
	.quad	1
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
	.globl	camlExample__make_268
camlExample__make_268:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L101
.L103:
	leaq	8(%r15), %rbx
	movq	$1024, -8(%rbx)
	movq	%rax, (%rbx)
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
	.type camlExample__make_268,@function
	.size camlExample__make_268,. - camlExample__make_268
	.text
	.align	16
	.globl	camlExample__add_271
camlExample__add_271:
	.cfi_startproc
.L104:
	movq	(%rax), %rdi
	leaq	-1(%rdi,%rbx), %rbx
	movq	%rbx, (%rax)
	movl	$1, %eax
	ret
	.cfi_endproc
	.type camlExample__add_271,@function
	.size camlExample__add_271,. - camlExample__add_271
	.text
	.align	16
	.globl	camlExample__read_275
camlExample__read_275:
	.cfi_startproc
.L105:
	movq	(%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__read_275,@function
	.size camlExample__read_275,. - camlExample__read_275
	.text
	.align	16
	.globl	camlExample__compute_283
camlExample__compute_283:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L106:
	movq	%rbx, (%rsp)
	call	camlExample__make_268@PLT
.L107:
	movq	%rax, 8(%rsp)
	movq	(%rsp), %rbx
	call	camlExample__add_271@PLT
.L108:
	movq	8(%rsp), %rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	jmp	camlExample__read_275@PLT
	.cfi_adjust_cfa_offset 24
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_283,@function
	.size camlExample__compute_283,. - camlExample__compute_283
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L109:
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	camlExample__2@GOTPCREL(%rip), %rbx
	movq	camlExample__3@GOTPCREL(%rip), %rdi
	call	caml_alloc3@PLT
.L110:
	leaq	8(%r15), %rsi
	movq	$3072, -8(%rsi)
	movq	%rax, (%rsi)
	movq	%rbx, 8(%rsi)
	movq	%rdi, 16(%rsi)
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	%rsi, (%rax)
	movq	camlExample__4@GOTPCREL(%rip), %rbx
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
	.quad	.L110
	.word	18
	.word	0
	.byte	1
	.byte	2
	.align	8
	.quad	.L108
	.word	33
	.word	1
	.word	8
	.align	4
	.long	(.L111 - .) + 0
	.align	8
	.quad	.L107
	.word	33
	.word	1
	.word	0
	.align	4
	.long	(.L112 - .) + 0
	.align	8
	.quad	.L102
	.word	18
	.word	1
	.word	1
	.byte	1
	.byte	0
	.align	8
	.align	4
.L111:
	.long	(.L114 - .) + 1409286144
	.long	65568
	.align	4
.L112:
	.long	(.L114 - .) + 1610612736
	.long	57504
.L113:
	.ascii	"example.ml\0"
	.align	4
.L114:
	.long	(.L113 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
