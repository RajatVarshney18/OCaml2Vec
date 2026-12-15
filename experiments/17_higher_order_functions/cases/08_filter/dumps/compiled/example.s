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
camlExample__4:
	.quad	camlExample__fun_289
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__3:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__filter_267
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
	.globl	camlExample__filter_267
camlExample__filter_267:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L102:
	movq	%rax, %rdi
	cmpq	(%r14), %r15
	jbe	.L103
.L104:
	testb	$1, %bl
	je	.L101
	movl	$1, %eax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.align	4
.L101:
	movq	%rdi, (%rsp)
	movq	8(%rbx), %rax
	movq	%rax, 8(%rsp)
	movq	(%rbx), %rax
	movq	%rax, 16(%rsp)
	movq	(%rdi), %rsi
	movq	%rdi, %rbx
	call	*%rsi
.L106:
	cmpq	$1, %rax
	je	.L100
	movq	(%rsp), %rax
	movq	8(%rsp), %rbx
	call	camlExample__filter_267@PLT
.L107:
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L108
.L110:
	leaq	8(%r15), %rbx
	movq	$2048, -8(%rbx)
	movq	16(%rsp), %rdi
	movq	%rdi, (%rbx)
	movq	%rax, 8(%rbx)
	movq	%rbx, %rax
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	ret
	.cfi_adjust_cfa_offset 24
	.align	4
.L100:
	movq	(%rsp), %rax
	movq	8(%rsp), %rbx
	jmp	.L102
.L108:
	call	caml_call_gc@PLT
.L109:
	jmp	.L110
.L103:
	call	caml_call_gc@PLT
.L105:
	jmp	.L104
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__filter_267,@function
	.size camlExample__filter_267,. - camlExample__filter_267
	.text
	.align	16
	.globl	camlExample__sum_272
camlExample__sum_272:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L112:
	testb	$1, %al
	je	.L111
	movl	$1, %eax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L111:
	movq	%rax, (%rsp)
	movq	8(%rax), %rax
	call	camlExample__sum_272@PLT
.L113:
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
	.globl	camlExample__fun_289
camlExample__fun_289:
	.cfi_startproc
.L114:
	cmpq	$1, %rax
	setg	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__fun_289,@function
	.size camlExample__fun_289,. - camlExample__fun_289
	.text
	.align	16
	.globl	camlExample__compute_276
camlExample__compute_276:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L115:
	subq	$72, %r15
	cmpq	(%r14), %r15
	jb	.L116
.L118:
	leaq	8(%r15), %rdi
	addq	$48, %rdi
	movq	$2048, -8(%rdi)
	movq	%rax, %rsi
	subq	%rbx, %rsi
	incq	%rsi
	movq	%rsi, (%rdi)
	movq	$1, 8(%rdi)
	leaq	-24(%rdi), %rsi
	movq	$2048, -8(%rsi)
	movq	%rbx, (%rsi)
	movq	%rdi, 8(%rsi)
	leaq	-24(%rsi), %rbx
	movq	$2048, -8(%rbx)
	movq	%rax, (%rbx)
	movq	%rsi, 8(%rbx)
	movq	camlExample__4@GOTPCREL(%rip), %rax
	call	camlExample__filter_267@PLT
.L119:
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__sum_272@PLT
	.cfi_adjust_cfa_offset 8
.L116:
	call	caml_call_gc@PLT
.L117:
	jmp	.L118
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_276,@function
	.size camlExample__compute_276,. - camlExample__compute_276
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L120:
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
	.long	(.L121 - .) + 0
	.align	8
	.quad	.L117
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	3
	.byte	1
	.byte	1
	.byte	1
	.align	8
	.quad	.L113
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L122 - .) + 0
	.align	8
	.quad	.L109
	.word	34
	.word	2
	.word	1
	.word	16
	.byte	1
	.byte	1
	.align	8
	.quad	.L107
	.word	33
	.word	1
	.word	16
	.align	4
	.long	(.L123 - .) + 0
	.align	8
	.quad	.L106
	.word	33
	.word	3
	.word	0
	.word	8
	.word	16
	.align	4
	.long	(.L124 - .) + 0
	.align	8
	.quad	.L105
	.word	34
	.word	2
	.word	3
	.word	5
	.byte	0
	.align	8
	.align	4
.L124:
	.long	(.L126 - .) + 1342177280
	.long	12560
	.align	4
.L121:
	.long	(.L127 - .) + -201326592
	.long	37216
	.align	4
.L122:
	.long	(.L128 - .) + 1543503872
	.long	28960
	.align	4
.L123:
	.long	(.L126 - .) + -1543503872
	.long	12784
.L125:
	.ascii	"example.ml\0"
	.align	4
.L128:
	.long	(.L125 - .) + 0
	.ascii	"Example.sum\0"
	.align	4
.L126:
	.long	(.L125 - .) + 0
	.ascii	"Example.filter\0"
	.align	4
.L127:
	.long	(.L125 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
