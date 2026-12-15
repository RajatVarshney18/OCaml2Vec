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
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__checked_267
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__apply_271
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_275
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
	.globl	camlExample__checked_267
camlExample__checked_267:
	.cfi_startproc
.L101:
	cmpq	$1, %rbx
	jge	.L100
	movq	camlStdlib@GOTPCREL(%rip), %rax
	movq	16(%rax), %rax
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L100:
	subq	%rbx, %rax
	incq	%rax
	ret
	.cfi_endproc
	.type camlExample__checked_267,@function
	.size camlExample__checked_267,. - camlExample__checked_267
	.text
	.align	16
	.globl	camlExample__apply_271
camlExample__apply_271:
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
	.type camlExample__apply_271,@function
	.size camlExample__apply_271,. - camlExample__apply_271
	.text
	.align	16
	.globl	camlExample__compute_275
camlExample__compute_275:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L109:
	movq	%rax, %rdi
	movq	%rdi, (%rsp)
	movq	%rbx, 8(%rsp)
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	(%rax), %rax
	movq	%rdi, %rbx
	call	camlExample__apply_271@PLT
.L110:
	leaq	.L108(%rip), %r11
	pushq	%r11
	.cfi_adjust_cfa_offset 8
	pushq	16(%r14)
	.cfi_adjust_cfa_offset 8
	movq	%rsp, 16(%r14)
	movq	24(%rsp), %rbx
	call	camlExample__apply_271@PLT
.L111:
	popq	16(%r14)
	.cfi_adjust_cfa_offset -8
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	.L106
	.align	4
.L108:
	movq	camlStdlib@GOTPCREL(%rip), %rbx
	movq	16(%rbx), %rbx
	cmpq	%rbx, %rax
	jne	.L107
	movq	(%rsp), %rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.align	4
.L107:
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L106:
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_275,@function
	.size camlExample__compute_275,. - camlExample__compute_275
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
	.quad	3
	.quad	.L111
	.word	49
	.word	1
	.word	16
	.align	4
	.long	(.L113 - .) + 0
	.align	8
	.quad	.L110
	.word	33
	.word	2
	.word	0
	.word	8
	.align	4
	.long	(.L114 - .) + 0
	.align	8
	.quad	.L105
	.word	18
	.word	2
	.word	1
	.word	5
	.byte	0
	.align	8
	.align	4
.L114:
	.long	(.L116 - .) + -1543503872
	.long	12704
	.align	4
.L113:
	.long	(.L116 - .) + -402653184
	.long	13072
.L115:
	.ascii	"example.ml\0"
	.align	4
.L116:
	.long	(.L115 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
