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
	.quad	camlExample__id_267
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__apply_270
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_274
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
	.globl	camlExample__id_267
camlExample__id_267:
	.cfi_startproc
.L100:
	ret
	.cfi_endproc
	.type camlExample__id_267,@function
	.size camlExample__id_267,. - camlExample__id_267
	.text
	.align	16
	.globl	camlExample__apply_270
camlExample__apply_270:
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
	.type camlExample__apply_270,@function
	.size camlExample__apply_270,. - camlExample__apply_270
	.text
	.align	16
	.globl	camlExample__fun_285
camlExample__fun_285:
	.cfi_startproc
.L105:
	movq	%rax, %rdi
	movq	16(%rbx), %rax
	subq	%rdi, %rax
	incq	%rax
	ret
	.cfi_endproc
	.type camlExample__fun_285,@function
	.size camlExample__fun_285,. - camlExample__fun_285
	.text
	.align	16
	.globl	camlExample__compute_274
camlExample__compute_274:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L106:
	movq	%rax, (%rsp)
	movq	%rbx, %rax
	call	camlExample__id_267@PLT
.L107:
	movq	%rax, 8(%rsp)
	subq	$32, %r15
	cmpq	(%r14), %r15
	jb	.L108
.L110:
	leaq	8(%r15), %rax
	movq	$3319, -8(%rax)
	movq	camlExample__fun_285@GOTPCREL(%rip), %rbx
	movq	%rbx, (%rax)
	movabsq	$72057594037927941, %rbx
	movq	%rbx, 8(%rax)
	movq	(%rsp), %rbx
	movq	%rbx, 16(%rax)
	call	camlExample__id_267@PLT
.L111:
	movq	8(%rsp), %rbx
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	jmp	camlExample__apply_270@PLT
	.cfi_adjust_cfa_offset 24
.L108:
	call	caml_call_gc@PLT
.L109:
	jmp	.L110
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_274,@function
	.size camlExample__compute_274,. - camlExample__compute_274
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L112:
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
	.quad	4
	.quad	.L111
	.word	33
	.word	1
	.word	8
	.align	4
	.long	(.L113 - .) + 0
	.align	8
	.quad	.L109
	.word	34
	.word	2
	.word	0
	.word	8
	.byte	1
	.byte	2
	.align	8
	.quad	.L107
	.word	33
	.word	1
	.word	0
	.align	4
	.long	(.L114 - .) + 0
	.align	8
	.quad	.L104
	.word	18
	.word	2
	.word	1
	.word	5
	.byte	0
	.align	8
	.align	4
.L113:
	.long	(.L116 - .) + -1275068416
	.long	12672
	.align	4
.L114:
	.long	(.L116 - .) + -805306368
	.long	13024
.L115:
	.ascii	"example.ml\0"
	.align	4
.L116:
	.long	(.L115 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
