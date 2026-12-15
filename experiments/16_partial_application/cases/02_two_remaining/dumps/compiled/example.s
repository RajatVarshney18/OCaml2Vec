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
	.quad	camlExample__combine_267
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry3
	.quad	0x300000000000007
	.quad	camlExample__apply2_272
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
	.globl	camlExample__combine_267
camlExample__combine_267:
	.cfi_startproc
.L100:
	subq	%rbx, %rax
	addq	%rdi, %rax
	ret
	.cfi_endproc
	.type camlExample__combine_267,@function
	.size camlExample__combine_267,. - camlExample__combine_267
	.text
	.align	16
	.globl	camlExample__apply2_272
camlExample__apply2_272:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L101:
	movq	%rax, %rsi
	movq	%rbx, %rax
	movq	%rdi, %rbx
	cmpq	(%r14), %r15
	jbe	.L102
.L103:
	movq	%rsi, %rdi
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	caml_apply2@PLT
	.cfi_adjust_cfa_offset 8
.L102:
	call	caml_call_gc@PLT
.L104:
	jmp	.L103
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__apply2_272,@function
	.size camlExample__apply2_272,. - camlExample__apply2_272
	.text
	.align	16
	.globl	camlExample__fun_292
camlExample__fun_292:
	.cfi_startproc
.L105:
	movq	%rax, %rsi
	movq	%rbx, %rdx
	movq	24(%rdi), %rax
	movq	%rsi, %rbx
	movq	%rdx, %rdi
	jmp	camlExample__combine_267@PLT
	.cfi_endproc
	.type camlExample__fun_292,@function
	.size camlExample__fun_292,. - camlExample__fun_292
	.text
	.align	16
	.globl	camlExample__compute_277
camlExample__compute_277:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L106:
	movq	camlExample@GOTPCREL(%rip), %rdi
	movq	(%rdi), %rdi
	subq	$48, %r15
	cmpq	(%r14), %r15
	jb	.L107
.L109:
	leaq	8(%r15), %rsi
	movq	$5367, -8(%rsi)
	movq	caml_curry2@GOTPCREL(%rip), %rdx
	movq	%rdx, (%rsi)
	movabsq	$144115188075855879, %rdx
	movq	%rdx, 8(%rsi)
	movq	camlExample__fun_292@GOTPCREL(%rip), %rdx
	movq	%rdx, 16(%rsi)
	movq	%rax, 24(%rsi)
	movq	%rdi, 32(%rsi)
	movl	$15, %edi
	movq	%rsi, %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__apply2_272@PLT
	.cfi_adjust_cfa_offset 8
.L107:
	call	caml_call_gc@PLT
.L108:
	jmp	.L109
	.cfi_adjust_cfa_offset -8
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
	.quad	.L108
	.word	18
	.word	3
	.word	1
	.word	3
	.word	5
	.byte	1
	.byte	4
	.align	8
	.quad	.L104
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
