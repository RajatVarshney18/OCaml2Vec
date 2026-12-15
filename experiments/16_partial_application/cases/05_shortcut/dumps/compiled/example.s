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
	.quad	caml_curry3
	.quad	0x300000000000007
	.quad	camlExample__combine_267
	.data
	.align	8
	.quad	4087
camlExample__3:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__apply_272
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry3
	.quad	0x300000000000007
	.quad	camlExample__apply2_276
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_281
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
	.globl	camlExample__apply_272
camlExample__apply_272:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L101:
	movq	%rax, %rdi
	movq	%rbx, %rax
	cmpq	(%r14), %r15
	jbe	.L102
.L103:
	movq	(%rdi), %rsi
	movq	%rdi, %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	*%rsi
	.cfi_adjust_cfa_offset 8
.L102:
	call	caml_call_gc@PLT
.L104:
	jmp	.L103
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__apply_272,@function
	.size camlExample__apply_272,. - camlExample__apply_272
	.text
	.align	16
	.globl	camlExample__apply2_276
camlExample__apply2_276:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L105:
	movq	%rax, %rsi
	movq	%rbx, %rax
	movq	%rdi, %rbx
	cmpq	(%r14), %r15
	jbe	.L106
.L107:
	movq	%rsi, %rdi
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	caml_apply2@PLT
	.cfi_adjust_cfa_offset 8
.L106:
	call	caml_call_gc@PLT
.L108:
	jmp	.L107
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__apply2_276,@function
	.size camlExample__apply2_276,. - camlExample__apply2_276
	.text
	.align	16
	.globl	camlExample__compute_281
camlExample__compute_281:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L109:
	movq	%rax, %rdi
	movq	%rbx, (%rsp)
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	(%rax), %rax
	movq	%rdi, %rbx
	call	camlExample__apply_272@PLT
.L110:
	movl	$15, %edi
	movq	(%rsp), %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__apply2_276@PLT
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_281,@function
	.size camlExample__compute_281,. - camlExample__compute_281
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L111:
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
	.quad	3
	.quad	.L110
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L112 - .) + 0
	.align	8
	.quad	.L108
	.word	18
	.word	3
	.word	1
	.word	3
	.word	7
	.byte	0
	.align	8
	.quad	.L104
	.word	18
	.word	2
	.word	1
	.word	5
	.byte	0
	.align	8
	.align	4
.L112:
	.long	(.L114 - .) + -1543503872
	.long	16800
.L113:
	.ascii	"example.ml\0"
	.align	4
.L114:
	.long	(.L113 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
