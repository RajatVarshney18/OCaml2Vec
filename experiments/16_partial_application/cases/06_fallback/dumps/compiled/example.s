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
camlExample__3:
	.quad	caml_curry3
	.quad	0x300000000000007
	.quad	camlExample__apply2_267
	.data
	.align	8
	.quad	3063
camlExample__2:
	.quad	camlExample__make_272
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_277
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
	.globl	camlExample__apply2_267
camlExample__apply2_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	movq	%rax, %rsi
	movq	%rbx, %rax
	movq	%rdi, %rbx
	cmpq	(%r14), %r15
	jbe	.L101
.L102:
	movq	%rsi, %rdi
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	caml_apply2@PLT
	.cfi_adjust_cfa_offset 8
.L101:
	call	caml_call_gc@PLT
.L103:
	jmp	.L102
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__apply2_267,@function
	.size camlExample__apply2_267,. - camlExample__apply2_267
	.text
	.align	16
	.globl	camlExample__make_272
camlExample__make_272:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L104:
	addq	$2, %rax
	subq	$32, %r15
	cmpq	(%r14), %r15
	jb	.L105
.L107:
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
.L105:
	call	caml_call_gc@PLT
.L106:
	jmp	.L107
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__make_272,@function
	.size camlExample__make_272,. - camlExample__make_272
	.text
	.align	16
	.globl	camlExample__fun_286
camlExample__fun_286:
	.cfi_startproc
.L108:
	movq	%rax, %rdi
	movq	16(%rbx), %rax
	subq	%rdi, %rax
	incq	%rax
	ret
	.cfi_endproc
	.type camlExample__fun_286,@function
	.size camlExample__fun_286,. - camlExample__fun_286
	.text
	.align	16
	.globl	camlExample__compute_277
camlExample__compute_277:
	.cfi_startproc
.L109:
	movq	%rax, %rsi
	movq	%rbx, %rdi
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	8(%rax), %rax
	movq	%rsi, %rbx
	jmp	camlExample__apply2_267@PLT
	.cfi_endproc
	.type camlExample__compute_277,@function
	.size camlExample__compute_277,. - camlExample__compute_277
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L110:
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
	.quad	2
	.quad	.L106
	.word	18
	.word	0
	.byte	1
	.byte	2
	.align	8
	.quad	.L103
	.word	18
	.word	3
	.word	1
	.word	3
	.word	7
	.byte	0
	.align	8
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
