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
camlExample__3:
	.quad	camlExample__make_adder_267
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__apply_272
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_276
	.data
	.align	8
	.quad	3840
	.globl	camlExample
camlExample:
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
	.globl	camlExample__make_adder_267
camlExample__make_adder_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	addq	$2, %rax
	subq	$32, %r15
	cmpq	(%r14), %r15
	jb	.L101
.L103:
	leaq	8(%r15), %rbx
	movq	$3319, -8(%rbx)
	movq	camlExample__fun_286@GOTPCREL(%rip), %rdi
	movq	%rdi, (%rbx)
	movabsq	$72057594037927941, %rdi
	movq	%rdi, 8(%rbx)
	movq	%rax, 16(%rbx)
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
	.type camlExample__make_adder_267,@function
	.size camlExample__make_adder_267,. - camlExample__make_adder_267
	.text
	.align	16
	.globl	camlExample__fun_286
camlExample__fun_286:
	.cfi_startproc
.L104:
	movq	16(%rbx), %rbx
	leaq	-1(%rbx,%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__fun_286,@function
	.size camlExample__fun_286,. - camlExample__fun_286
	.text
	.align	16
	.globl	camlExample__apply_272
camlExample__apply_272:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L105:
	movq	%rax, %rdi
	movq	%rbx, %rax
	cmpq	(%r14), %r15
	jbe	.L106
.L107:
	movq	(%rdi), %rsi
	movq	%rdi, %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	*%rsi
	.cfi_adjust_cfa_offset 8
.L106:
	call	caml_call_gc@PLT
.L108:
	jmp	.L107
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__apply_272,@function
	.size camlExample__apply_272,. - camlExample__apply_272
	.text
	.align	16
	.globl	camlExample__compute_276
camlExample__compute_276:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L109:
	movq	%rax, (%rsp)
	movq	%rbx, 16(%rsp)
	call	camlExample__make_adder_267@PLT
.L110:
	movq	%rax, 8(%rsp)
	movq	16(%rsp), %rax
	call	camlExample__make_adder_267@PLT
.L111:
	movq	(%rsp), %rbx
	call	camlExample__apply_272@PLT
.L112:
	movq	%rax, (%rsp)
	movq	8(%rsp), %rax
	movq	16(%rsp), %rbx
	call	camlExample__apply_272@PLT
.L113:
	movq	(%rsp), %rbx
	subq	%rbx, %rax
	incq	%rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_276,@function
	.size camlExample__compute_276,. - camlExample__compute_276
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L114:
	movq	camlExample__3@GOTPCREL(%rip), %rax
	movq	camlExample@GOTPCREL(%rip), %rbx
	movq	%rax, (%rbx)
	movq	camlExample__2@GOTPCREL(%rip), %rax
	movq	%rax, 8(%rbx)
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	%rax, 16(%rbx)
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
	.quad	6
	.quad	.L113
	.word	33
	.word	1
	.word	0
	.align	4
	.long	(.L115 - .) + 0
	.align	8
	.quad	.L112
	.word	33
	.word	2
	.word	8
	.word	16
	.align	4
	.long	(.L116 - .) + 0
	.align	8
	.quad	.L111
	.word	33
	.word	3
	.word	0
	.word	8
	.word	16
	.align	4
	.long	(.L117 - .) + 0
	.align	8
	.quad	.L110
	.word	33
	.word	2
	.word	0
	.word	16
	.align	4
	.long	(.L118 - .) + 0
	.align	8
	.quad	.L108
	.word	18
	.word	2
	.word	1
	.word	5
	.byte	0
	.align	8
	.quad	.L102
	.word	18
	.word	0
	.byte	1
	.byte	2
	.align	8
	.align	4
.L117:
	.long	(.L120 - .) + -1409286144
	.long	25072
	.align	4
.L118:
	.long	(.L120 - .) + 1476395008
	.long	24736
	.align	4
.L115:
	.long	(.L120 - .) + 738197504
	.long	28704
	.align	4
.L116:
	.long	(.L120 - .) + 1543503872
	.long	28896
.L119:
	.ascii	"example.ml\0"
	.align	4
.L120:
	.long	(.L119 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
