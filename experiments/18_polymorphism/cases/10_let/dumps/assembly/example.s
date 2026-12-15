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
	.quad	camlExample__local_271
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_267
	.data
	.align	8
	.quad	1792
	.globl	camlExample
camlExample:
	.quad	1
	.data
	.align	8
	.globl	camlExample__gc_roots
camlExample__gc_roots:
	.quad	camlExample
	.quad	0
	.text
	.align	16
	.globl	camlExample__compute_267
camlExample__compute_267:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L101:
	movq	%rax, 8(%rsp)
	movq	%rbx, (%rsp)
	cmpq	(%r14), %r15
	jbe	.L102
.L103:
	cmpq	%rbx, %rax
	setl	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	call	camlExample__local_271@PLT
.L105:
	cmpq	$1, %rax
	je	.L100
	movq	8(%rsp), %rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	jmp	camlExample__local_271@PLT
	.cfi_adjust_cfa_offset 24
	.align	4
.L100:
	movq	(%rsp), %rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	jmp	camlExample__local_271@PLT
	.cfi_adjust_cfa_offset 24
.L102:
	call	caml_call_gc@PLT
.L104:
	jmp	.L103
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_267,@function
	.size camlExample__compute_267,. - camlExample__compute_267
	.text
	.align	16
	.globl	camlExample__local_271
camlExample__local_271:
	.cfi_startproc
.L106:
	ret
	.cfi_endproc
	.type camlExample__local_271,@function
	.size camlExample__local_271,. - camlExample__local_271
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L107:
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	camlExample@GOTPCREL(%rip), %rbx
	movq	%rax, (%rbx)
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
	.word	33
	.word	2
	.word	0
	.word	8
	.align	4
	.long	(.L108 - .) + 0
	.align	8
	.quad	.L104
	.word	34
	.word	4
	.word	0
	.word	1
	.word	3
	.word	8
	.byte	0
	.align	8
	.align	4
.L108:
	.long	(.L110 - .) + 1207959552
	.long	12368
.L109:
	.ascii	"example.ml\0"
	.align	4
.L110:
	.long	(.L109 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
