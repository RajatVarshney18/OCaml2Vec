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
camlExample__2:
	.quad	camlExample__read_273
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_280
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
	.globl	camlExample__read_273
camlExample__read_273:
	.cfi_startproc
.L105:
	movq	%rax, %rbx
	testb	$1, %bl
	je	.L103
	sarq	$1, %rbx
	testq	%rbx, %rbx
	je	.L104
	movl	$41, %eax
	ret
	.align	4
.L104:
	movl	$21, %eax
	ret
	.align	4
.L103:
	movzbq	-8(%rbx), %rax
	cmpq	$1, %rax
	je	.L101
	ja	.L100
.L102:
	movq	(%rbx), %rax
	ret
	.align	4
.L101:
	movq	8(%rbx), %rax
	movq	(%rbx), %rbx
	leaq	-1(%rbx,%rax), %rax
	ret
	.align	4
.L100:
	movq	(%rbx), %rax
	addq	$2, %rax
	ret
	.cfi_endproc
	.type camlExample__read_273,@function
	.size camlExample__read_273,. - camlExample__read_273
	.text
	.align	16
	.globl	camlExample__compute_280
camlExample__compute_280:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L111:
	movq	%rax, %rdi
	cmpq	$1, %rdi
	jne	.L110
	movl	$1, %eax
	jmp	.L106
	.align	4
.L110:
	cmpq	$1, %rbx
	jne	.L109
	movl	$3, %eax
	jmp	.L106
	.align	4
.L109:
	cmpq	$1, %rdi
	jge	.L108
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L112
.L114:
	leaq	8(%r15), %rax
	movq	$1024, -8(%rax)
	movq	%rdi, (%rax)
	jmp	.L106
	.align	4
.L108:
	cmpq	$1, %rbx
	jge	.L107
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L115
.L117:
	leaq	8(%r15), %rax
	movq	$2049, -8(%rax)
	movq	%rdi, (%rax)
	movq	%rbx, 8(%rax)
	jmp	.L106
	.align	4
.L107:
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L118
.L120:
	leaq	8(%r15), %rax
	movq	$1026, -8(%rax)
	movq	%rbx, (%rax)
.L106:
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__read_273@PLT
	.cfi_adjust_cfa_offset 8
.L118:
	call	caml_call_gc@PLT
.L119:
	jmp	.L120
.L115:
	call	caml_call_gc@PLT
.L116:
	jmp	.L117
.L112:
	call	caml_call_gc@PLT
.L113:
	jmp	.L114
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_280,@function
	.size camlExample__compute_280,. - camlExample__compute_280
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L121:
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
	.quad	3
	.quad	.L119
	.word	18
	.word	1
	.word	3
	.byte	1
	.byte	0
	.align	8
	.quad	.L116
	.word	18
	.word	2
	.word	3
	.word	5
	.byte	1
	.byte	1
	.align	8
	.quad	.L113
	.word	18
	.word	1
	.word	5
	.byte	1
	.byte	0
	.align	8
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
