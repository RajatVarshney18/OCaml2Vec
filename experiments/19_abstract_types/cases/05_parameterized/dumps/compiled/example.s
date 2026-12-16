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
	.quad	camlExample__compute_279
	.data
	.align	8
	.quad	3063
camlExample__2:
	.quad	camlExample__read_272
	.quad	0x100000000000005
	.data
	.align	8
	.quad	3063
camlExample__1:
	.quad	camlExample__make_269
	.quad	0x100000000000005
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
	.globl	camlExample__make_269
camlExample__make_269:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	subq	$16, %r15
	cmpq	(%r14), %r15
	jb	.L101
.L103:
	leaq	8(%r15), %rbx
	movq	$1024, -8(%rbx)
	movq	%rax, (%rbx)
	movq	%rbx, %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L101:
	call	caml_call_gc@PLT
.L102:
	jmp	.L103
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__make_269,@function
	.size camlExample__make_269,. - camlExample__make_269
	.text
	.align	16
	.globl	camlExample__read_272
camlExample__read_272:
	.cfi_startproc
.L104:
	movq	(%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__read_272,@function
	.size camlExample__read_272,. - camlExample__read_272
	.text
	.align	16
	.globl	camlExample__compute_279
camlExample__compute_279:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L105:
	movq	%rax, (%rsp)
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L106
.L108:
	leaq	8(%r15), %rdi
	movq	$2048, -8(%rdi)
	movq	%rax, (%rdi)
	movq	%rbx, 8(%rdi)
	movq	%rdi, %rax
	call	camlExample__make_269@PLT
.L109:
	call	camlExample__read_272@PLT
.L110:
	addq	$8, %rax
	movq	(%rax), %rax
	movq	%rax, 8(%rsp)
	movq	(%rsp), %rax
	call	camlExample__make_269@PLT
.L111:
	call	camlExample__read_272@PLT
.L112:
	movq	8(%rsp), %rbx
	subq	%rbx, %rax
	incq	%rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
.L106:
	call	caml_call_gc@PLT
.L107:
	jmp	.L108
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__compute_279,@function
	.size camlExample__compute_279,. - camlExample__compute_279
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L113:
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	camlExample__2@GOTPCREL(%rip), %rbx
	call	caml_alloc2@PLT
.L114:
	leaq	8(%r15), %rdi
	movq	$2048, -8(%rdi)
	movq	%rax, (%rdi)
	movq	%rbx, 8(%rdi)
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	%rdi, (%rax)
	movq	camlExample__3@GOTPCREL(%rip), %rbx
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
	.quad	7
	.quad	.L114
	.word	18
	.word	0
	.byte	1
	.byte	1
	.align	8
	.quad	.L112
	.word	33
	.word	1
	.word	8
	.align	4
	.long	(.L115 - .) + 0
	.align	8
	.quad	.L111
	.word	33
	.word	1
	.word	8
	.align	4
	.long	(.L116 - .) + 0
	.align	8
	.quad	.L110
	.word	33
	.word	1
	.word	0
	.align	4
	.long	(.L117 - .) + 0
	.align	8
	.quad	.L109
	.word	33
	.word	1
	.word	0
	.align	4
	.long	(.L118 - .) + 0
	.align	8
	.quad	.L107
	.word	34
	.word	3
	.word	0
	.word	1
	.word	3
	.byte	1
	.byte	1
	.align	8
	.quad	.L102
	.word	18
	.word	1
	.word	1
	.byte	1
	.byte	0
	.align	8
	.align	4
.L118:
	.long	(.L120 - .) + 536870912
	.long	45953
	.align	4
.L115:
	.long	(.L120 - .) + -1677721600
	.long	45344
	.align	4
.L117:
	.long	(.L120 - .) + 603979776
	.long	45793
	.align	4
.L116:
	.long	(.L120 - .) + -1677721600
	.long	45488
.L119:
	.ascii	"example.ml\0"
	.align	4
.L120:
	.long	(.L119 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
