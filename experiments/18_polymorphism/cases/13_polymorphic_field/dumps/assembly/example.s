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
	.quad	camlExample__fun_286
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry3
	.quad	0x300000000000007
	.quad	camlExample__test_269
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_275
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
	.globl	camlExample__test_269
camlExample__test_269:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L100:
	movq	%rax, (%rsp)
	movq	%rbx, 8(%rsp)
	movq	(%rax), %rsi
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L101
.L103:
	leaq	8(%r15), %rax
	movq	$2048, -8(%rax)
	movq	%rbx, (%rax)
	movq	%rdi, 8(%rax)
	movq	(%rsi), %rdi
	movq	%rsi, %rbx
	call	*%rdi
.L104:
	movq	8(%rax), %rax
	movq	%rax, 16(%rsp)
	movq	(%rsp), %rax
	movq	(%rax), %rbx
	movq	(%rbx), %rdi
	movq	8(%rsp), %rax
	call	*%rdi
.L105:
	movq	16(%rsp), %rbx
	subq	%rbx, %rax
	incq	%rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
.L101:
	call	caml_call_gc@PLT
.L102:
	jmp	.L103
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__test_269,@function
	.size camlExample__test_269,. - camlExample__test_269
	.text
	.align	16
	.globl	camlExample__fun_286
camlExample__fun_286:
	.cfi_startproc
.L106:
	ret
	.cfi_endproc
	.type camlExample__fun_286,@function
	.size camlExample__fun_286,. - camlExample__fun_286
	.text
	.align	16
	.globl	camlExample__compute_275
camlExample__compute_275:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L107:
	movq	%rax, %rsi
	movq	%rbx, %rdi
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L108
.L110:
	leaq	8(%r15), %rax
	movq	$1024, -8(%rax)
	movq	camlExample__3@GOTPCREL(%rip), %rbx
	movq	%rbx, (%rax)
	movq	%rsi, %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__test_269@PLT
	.cfi_adjust_cfa_offset 8
.L108:
	call	caml_call_gc@PLT
.L109:
	jmp	.L110
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_275,@function
	.size camlExample__compute_275,. - camlExample__compute_275
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L111:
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
	.quad	4
	.quad	.L109
	.word	18
	.word	2
	.word	5
	.word	7
	.byte	1
	.byte	0
	.align	8
	.quad	.L105
	.word	33
	.word	1
	.word	16
	.align	4
	.long	(.L112 - .) + 0
	.align	8
	.quad	.L104
	.word	33
	.word	2
	.word	0
	.word	8
	.align	4
	.long	(.L113 - .) + 0
	.align	8
	.quad	.L102
	.word	34
	.word	5
	.word	0
	.word	3
	.word	5
	.word	7
	.word	8
	.byte	1
	.byte	1
	.align	8
	.align	4
.L113:
	.long	(.L115 - .) + 1543503872
	.long	16544
	.align	4
.L112:
	.long	(.L115 - .) + 738197504
	.long	20512
.L114:
	.ascii	"example.ml\0"
	.align	4
.L115:
	.long	(.L114 - .) + 0
	.ascii	"Example.test\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
