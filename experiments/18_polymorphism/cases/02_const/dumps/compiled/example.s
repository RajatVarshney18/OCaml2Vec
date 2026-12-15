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
	.quad	camlExample__const_267
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_271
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
	.globl	camlExample__const_267
camlExample__const_267:
	.cfi_startproc
.L100:
	ret
	.cfi_endproc
	.type camlExample__const_267,@function
	.size camlExample__const_267,. - camlExample__const_267
	.text
	.align	16
	.globl	camlExample__compute_271
camlExample__compute_271:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L102:
	movq	%rax, %rdi
	movq	%rdi, (%rsp)
	movq	%rbx, 8(%rsp)
	cmpq	%rbx, %rdi
	setl	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	movq	%rdi, %rbx
	call	camlExample__const_267@PLT
.L103:
	cmpq	$1, %rax
	je	.L101
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L104
.L106:
	leaq	8(%r15), %rbx
	movq	$2048, -8(%rbx)
	movq	(%rsp), %rax
	movq	%rax, (%rbx)
	movq	8(%rsp), %rdi
	movq	%rdi, 8(%rbx)
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	jmp	camlExample__const_267@PLT
	.cfi_adjust_cfa_offset 24
	.align	4
.L101:
	movq	8(%rsp), %rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
.L104:
	call	caml_call_gc@PLT
.L105:
	jmp	.L106
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_271,@function
	.size camlExample__compute_271,. - camlExample__compute_271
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
	.quad	.L105
	.word	34
	.word	2
	.word	0
	.word	8
	.byte	1
	.byte	1
	.align	8
	.quad	.L103
	.word	33
	.word	2
	.word	0
	.word	8
	.align	4
	.long	(.L108 - .) + 0
	.align	8
	.align	4
.L108:
	.long	(.L110 - .) + -1342177280
	.long	8656
.L109:
	.ascii	"example.ml\0"
	.align	4
.L110:
	.long	(.L109 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
