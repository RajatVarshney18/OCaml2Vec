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
	.quad	camlExample__map_267
	.data
	.align	8
	.quad	3063
camlExample__2:
	.quad	camlExample__sum_272
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_276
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
	.globl	camlExample__map_267
camlExample__map_267:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L101:
	testb	$1, %bl
	je	.L100
	movl	$1, %eax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.align	4
.L100:
	movq	%rbx, (%rsp)
	movq	%rax, 8(%rsp)
	movq	8(%rbx), %rbx
	call	camlExample__map_267@PLT
.L102:
	movq	%rax, 16(%rsp)
	movq	(%rsp), %rax
	movq	(%rax), %rax
	movq	8(%rsp), %rbx
	movq	(%rbx), %rdi
	call	*%rdi
.L103:
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L104
.L106:
	leaq	8(%r15), %rbx
	movq	$2048, -8(%rbx)
	movq	%rax, (%rbx)
	movq	16(%rsp), %rax
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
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
	.type camlExample__map_267,@function
	.size camlExample__map_267,. - camlExample__map_267
	.text
	.align	16
	.globl	camlExample__sum_272
camlExample__sum_272:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L108:
	testb	$1, %al
	je	.L107
	movl	$1, %eax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L107:
	movq	%rax, (%rsp)
	movq	8(%rax), %rax
	call	camlExample__sum_272@PLT
.L109:
	movq	%rax, %rbx
	movq	(%rsp), %rax
	movq	(%rax), %rax
	addq	%rbx, %rax
	decq	%rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__sum_272,@function
	.size camlExample__sum_272,. - camlExample__sum_272
	.text
	.align	16
	.globl	camlExample__compute_276
camlExample__compute_276:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L112:
	movq	%rbx, %rdi
	cmpq	$1, %rax
	jge	.L111
	movl	$1, %ebx
	jmp	.L110
	.align	4
.L111:
	subq	$72, %r15
	cmpq	(%r14), %r15
	jb	.L113
.L115:
	leaq	8(%r15), %rbx
	addq	$48, %rbx
	movq	$2048, -8(%rbx)
	leaq	-1(%rax,%rdi), %rsi
	movq	%rsi, (%rbx)
	movq	$1, 8(%rbx)
	leaq	-24(%rbx), %rsi
	movq	$2048, -8(%rsi)
	movq	%rdi, (%rsi)
	movq	%rbx, 8(%rsi)
	leaq	-24(%rsi), %rbx
	movq	$2048, -8(%rbx)
	movq	%rax, (%rbx)
	movq	%rsi, 8(%rbx)
.L110:
	subq	$32, %r15
	cmpq	(%r14), %r15
	jb	.L116
.L118:
	leaq	8(%r15), %rax
	movq	$3319, -8(%rax)
	movq	camlExample__fun_290@GOTPCREL(%rip), %rsi
	movq	%rsi, (%rax)
	movabsq	$72057594037927941, %rsi
	movq	%rsi, 8(%rax)
	movq	%rdi, 16(%rax)
	call	camlExample__map_267@PLT
.L119:
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__sum_272@PLT
	.cfi_adjust_cfa_offset 8
.L116:
	call	caml_call_gc@PLT
.L117:
	jmp	.L118
.L113:
	call	caml_call_gc@PLT
.L114:
	jmp	.L115
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_276,@function
	.size camlExample__compute_276,. - camlExample__compute_276
	.text
	.align	16
	.globl	camlExample__fun_290
camlExample__fun_290:
	.cfi_startproc
.L120:
	movq	16(%rbx), %rbx
	leaq	-1(%rax,%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__fun_290,@function
	.size camlExample__fun_290,. - camlExample__fun_290
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L121:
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
	.quad	7
	.quad	.L119
	.word	17
	.word	0
	.align	4
	.long	(.L122 - .) + 0
	.align	8
	.quad	.L117
	.word	18
	.word	2
	.word	3
	.word	5
	.byte	1
	.byte	2
	.align	8
	.quad	.L114
	.word	18
	.word	2
	.word	1
	.word	5
	.byte	3
	.byte	1
	.byte	1
	.byte	1
	.align	8
	.quad	.L109
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L123 - .) + 0
	.align	8
	.quad	.L105
	.word	34
	.word	2
	.word	1
	.word	16
	.byte	1
	.byte	1
	.align	8
	.quad	.L103
	.word	33
	.word	1
	.word	16
	.align	4
	.long	(.L124 - .) + 0
	.align	8
	.quad	.L102
	.word	33
	.word	2
	.word	0
	.word	8
	.align	4
	.long	(.L125 - .) + 0
	.align	8
	.align	4
.L123:
	.long	(.L127 - .) + 1543503872
	.long	28960
	.align	4
.L124:
	.long	(.L128 - .) + 1140850688
	.long	12512
	.align	4
.L125:
	.long	(.L128 - .) + 1879048192
	.long	12624
	.align	4
.L122:
	.long	(.L129 - .) + 2080374784
	.long	45152
.L126:
	.ascii	"example.ml\0"
	.align	4
.L127:
	.long	(.L126 - .) + 0
	.ascii	"Example.sum\0"
	.align	4
.L128:
	.long	(.L126 - .) + 0
	.ascii	"Example.map\0"
	.align	4
.L129:
	.long	(.L126 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
