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
	.quad	camlExample__compute_268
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
	.globl	camlExample__compute_268
camlExample__compute_268:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L101:
	cmpq	$1, %rax
	jge	.L100
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L102
.L104:
	leaq	8(%r15), %rdi
	movq	$2048, -8(%rdi)
	movq	camlExample@GOTPCREL(%rip), %rsi
	movq	(%rsi), %rsi
	movq	%rsi, (%rdi)
	leaq	-1(%rax,%rbx), %rax
	movq	%rax, 8(%rdi)
	movq	%rdi, %rax
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L100:
	leaq	-1(%rax,%rbx), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L102:
	call	caml_call_gc@PLT
.L103:
	jmp	.L104
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_268,@function
	.size camlExample__compute_268,. - camlExample__compute_268
	.data
	.align	8
	.quad	3068
	.globl	camlExample__1
camlExample__1:
	.ascii	"Example.E"
	.space	6
	.byte	6
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L105:
	movl	$1, %edi
	call	caml_fresh_oo_id@PLT
	call	caml_alloc2@PLT
.L106:
	leaq	8(%r15), %rbx
	movq	$2296, -8(%rbx)
	movq	camlExample__1@GOTPCREL(%rip), %rdi
	movq	%rdi, (%rbx)
	movq	%rax, 8(%rbx)
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	%rbx, (%rax)
	movq	camlExample__2@GOTPCREL(%rip), %rbx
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
	.quad	2
	.quad	.L106
	.word	18
	.word	1
	.word	1
	.byte	1
	.byte	1
	.align	8
	.quad	.L103
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	1
	.byte	1
	.align	8
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
