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
	.quad	camlExample__compute_269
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
	.globl	camlExample__compute_269
camlExample__compute_269:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L107:
	leaq	.L103(%rip), %r11
	pushq	%r11
	.cfi_adjust_cfa_offset 8
	pushq	16(%r14)
	.cfi_adjust_cfa_offset 8
	movq	%rsp, 16(%r14)
	cmpq	$1, %rax
	jge	.L106
	movq	%rbx, 16(%rsp)
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	(%rax), %rax
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L106:
	cmpq	$1, %rbx
	jne	.L105
	movq	%rbx, 16(%rsp)
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L108
.L110:
	leaq	8(%r15), %rbx
	movq	$2048, -8(%rbx)
	movq	camlExample@GOTPCREL(%rip), %rdi
	movq	8(%rdi), %rdi
	movq	%rdi, (%rbx)
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L105:
	leaq	-1(%rax,%rbx), %rax
.L104:
	popq	16(%r14)
	.cfi_adjust_cfa_offset -8
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	.L100
	.align	4
.L103:
	movq	camlExample@GOTPCREL(%rip), %rbx
	movq	(%rbx), %rdi
	cmpq	%rdi, %rax
	jne	.L102
	movq	(%rsp), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L102:
	movq	8(%rbx), %rbx
	movq	(%rax), %rdi
	cmpq	%rbx, %rdi
	jne	.L101
	movq	8(%rax), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L101:
	movq	16(%r14), %rsp
	popq	16(%r14)
	popq	%r11
	jmp	*%r11
	.align	4
.L100:
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L108:
	call	caml_call_gc@PLT
.L109:
	jmp	.L110
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_269,@function
	.size camlExample__compute_269,. - camlExample__compute_269
	.data
	.align	8
	.quad	3068
	.globl	camlExample__2
camlExample__2:
	.ascii	"Example.E"
	.space	6
	.byte	6
	.data
	.align	8
	.quad	3068
	.globl	camlExample__1
camlExample__1:
	.ascii	"Example.Stop"
	.space	3
	.byte	3
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L111:
	movl	$1, %edi
	call	caml_fresh_oo_id@PLT
	call	caml_alloc2@PLT
.L112:
	leaq	8(%r15), %rbx
	movq	$2296, -8(%rbx)
	movq	camlExample__1@GOTPCREL(%rip), %rdi
	movq	%rdi, (%rbx)
	movq	%rax, 8(%rbx)
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	%rbx, (%rax)
	movl	$1, %edi
	call	caml_fresh_oo_id@PLT
	call	caml_alloc2@PLT
.L113:
	leaq	8(%r15), %rbx
	movq	$2296, -8(%rbx)
	movq	camlExample__2@GOTPCREL(%rip), %rdi
	movq	%rdi, (%rbx)
	movq	%rax, 8(%rbx)
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	%rbx, 8(%rax)
	movq	camlExample__3@GOTPCREL(%rip), %rbx
	movq	%rbx, 16(%rax)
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
	.quad	3
	.quad	.L113
	.word	18
	.word	1
	.word	1
	.byte	1
	.byte	1
	.align	8
	.quad	.L112
	.word	18
	.word	1
	.word	1
	.byte	1
	.byte	1
	.align	8
	.quad	.L109
	.word	34
	.word	2
	.word	1
	.word	16
	.byte	1
	.byte	1
	.align	8
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
