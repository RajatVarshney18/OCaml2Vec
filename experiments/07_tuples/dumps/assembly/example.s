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
camlExample__9:
	.quad	camlExample__second_274
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__8:
	.quad	caml_tuplify2
	.quad	0xfe00000000000007
	.quad	camlExample__sum_277
	.data
	.align	8
	.quad	4087
camlExample__7:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__triple_282
	.data
	.align	8
	.quad	4087
camlExample__6:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__nested_286
	.data
	.align	8
	.quad	4087
camlExample__5:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__mixed_290
	.data
	.align	8
	.quad	4087
camlExample__4:
	.quad	caml_tuplify2
	.quad	0xfe00000000000007
	.quad	camlExample__swap_294
	.data
	.align	8
	.quad	4087
camlExample__3:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__bound_299
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__choose_304
	.data
	.align	8
	.quad	4087
camlExample__11:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__pair_267
	.data
	.align	8
	.quad	3063
camlExample__10:
	.quad	camlExample__first_271
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__eliminated_308
	.data
	.align	8
	.quad	12032
	.globl	camlExample
camlExample:
	.quad	1
	.quad	1
	.quad	1
	.quad	1
	.quad	1
	.quad	1
	.quad	1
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
	.globl	camlExample__pair_267
camlExample__pair_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L101
.L103:
	leaq	8(%r15), %rdi
	movq	$2048, -8(%rdi)
	movq	%rax, (%rdi)
	movq	%rbx, 8(%rdi)
	movq	%rdi, %rax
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
	.type camlExample__pair_267,@function
	.size camlExample__pair_267,. - camlExample__pair_267
	.text
	.align	16
	.globl	camlExample__first_271
camlExample__first_271:
	.cfi_startproc
.L104:
	movq	(%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__first_271,@function
	.size camlExample__first_271,. - camlExample__first_271
	.text
	.align	16
	.globl	camlExample__second_274
camlExample__second_274:
	.cfi_startproc
.L105:
	movq	8(%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__second_274,@function
	.size camlExample__second_274,. - camlExample__second_274
	.text
	.align	16
	.globl	camlExample__sum_277
camlExample__sum_277:
	.cfi_startproc
.L106:
	leaq	-1(%rax,%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__sum_277,@function
	.size camlExample__sum_277,. - camlExample__sum_277
	.text
	.align	16
	.globl	camlExample__triple_282
camlExample__triple_282:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L107:
	subq	$32, %r15
	cmpq	(%r14), %r15
	jb	.L108
.L110:
	leaq	8(%r15), %rdi
	movq	$3072, -8(%rdi)
	movq	%rax, (%rdi)
	movq	%rbx, 8(%rdi)
	leaq	-1(%rax,%rbx), %rax
	movq	%rax, 16(%rdi)
	movq	%rdi, %rax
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
	.type camlExample__triple_282,@function
	.size camlExample__triple_282,. - camlExample__triple_282
	.text
	.align	16
	.globl	camlExample__nested_286
camlExample__nested_286:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L111:
	subq	$72, %r15
	cmpq	(%r14), %r15
	jb	.L112
.L114:
	leaq	8(%r15), %rdi
	addq	$48, %rdi
	movq	$2048, -8(%rdi)
	movq	%rbx, (%rdi)
	movq	%rax, 8(%rdi)
	leaq	-24(%rdi), %rsi
	movq	$2048, -8(%rsi)
	movq	%rax, (%rsi)
	movq	%rbx, 8(%rsi)
	leaq	-24(%rsi), %rax
	movq	$2048, -8(%rax)
	movq	%rsi, (%rax)
	movq	%rdi, 8(%rax)
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L112:
	call	caml_call_gc@PLT
.L113:
	jmp	.L114
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__nested_286,@function
	.size camlExample__nested_286,. - camlExample__nested_286
	.text
	.align	16
	.globl	camlExample__mixed_290
camlExample__mixed_290:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L115:
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L116
.L118:
	leaq	8(%r15), %rdi
	movq	$2048, -8(%rdi)
	movq	%rax, (%rdi)
	cmpq	%rbx, %rax
	setl	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	movq	%rax, 8(%rdi)
	movq	%rdi, %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L116:
	call	caml_call_gc@PLT
.L117:
	jmp	.L118
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__mixed_290,@function
	.size camlExample__mixed_290,. - camlExample__mixed_290
	.text
	.align	16
	.globl	camlExample__swap_294
camlExample__swap_294:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L119:
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L120
.L122:
	leaq	8(%r15), %rdi
	movq	$2048, -8(%rdi)
	movq	%rbx, (%rdi)
	movq	%rax, 8(%rdi)
	movq	%rdi, %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L120:
	call	caml_call_gc@PLT
.L121:
	jmp	.L122
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__swap_294,@function
	.size camlExample__swap_294,. - camlExample__swap_294
	.text
	.align	16
	.globl	camlExample__bound_299
camlExample__bound_299:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L123:
	call	camlExample__pair_267@PLT
.L124:
	movq	8(%rax), %rbx
	movq	(%rax), %rax
	leaq	-1(%rax,%rbx), %rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__bound_299,@function
	.size camlExample__bound_299,. - camlExample__bound_299
	.text
	.align	16
	.globl	camlExample__choose_304
camlExample__choose_304:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L126:
	movq	%rax, %rdi
	cmpq	%rbx, %rdi
	jge	.L125
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L127
.L129:
	leaq	8(%r15), %rax
	movq	$2048, -8(%rax)
	movq	%rdi, (%rax)
	movq	%rbx, 8(%rax)
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.align	4
.L125:
	subq	$24, %r15
	cmpq	(%r14), %r15
	jb	.L130
.L132:
	leaq	8(%r15), %rax
	movq	$2048, -8(%rax)
	movq	%rbx, (%rax)
	movq	%rdi, 8(%rax)
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
.L130:
	call	caml_call_gc@PLT
.L131:
	jmp	.L132
.L127:
	call	caml_call_gc@PLT
.L128:
	jmp	.L129
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__choose_304,@function
	.size camlExample__choose_304,. - camlExample__choose_304
	.text
	.align	16
	.globl	camlExample__eliminated_308
camlExample__eliminated_308:
	.cfi_startproc
.L133:
	leaq	-1(%rax,%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__eliminated_308,@function
	.size camlExample__eliminated_308,. - camlExample__eliminated_308
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L134:
	movq	camlExample__11@GOTPCREL(%rip), %rax
	movq	camlExample@GOTPCREL(%rip), %rbx
	movq	%rax, (%rbx)
	movq	camlExample__10@GOTPCREL(%rip), %rax
	movq	%rax, 8(%rbx)
	movq	camlExample__9@GOTPCREL(%rip), %rax
	movq	%rax, 16(%rbx)
	movq	camlExample__8@GOTPCREL(%rip), %rax
	movq	%rax, 24(%rbx)
	movq	camlExample__7@GOTPCREL(%rip), %rax
	movq	%rax, 32(%rbx)
	movq	camlExample__6@GOTPCREL(%rip), %rax
	movq	%rax, 40(%rbx)
	movq	camlExample__5@GOTPCREL(%rip), %rax
	movq	%rax, 48(%rbx)
	movq	camlExample__4@GOTPCREL(%rip), %rax
	movq	%rax, 56(%rbx)
	movq	camlExample__3@GOTPCREL(%rip), %rax
	movq	%rax, 64(%rbx)
	movq	camlExample__2@GOTPCREL(%rip), %rax
	movq	%rax, 72(%rbx)
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	%rax, 80(%rbx)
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
	.quad	8
	.quad	.L131
	.word	18
	.word	2
	.word	3
	.word	5
	.byte	1
	.byte	1
	.align	8
	.quad	.L128
	.word	18
	.word	2
	.word	3
	.word	5
	.byte	1
	.byte	1
	.align	8
	.quad	.L124
	.word	17
	.word	0
	.align	4
	.long	(.L135 - .) + 0
	.align	8
	.quad	.L121
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	1
	.byte	1
	.align	8
	.quad	.L117
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	1
	.byte	1
	.align	8
	.quad	.L113
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	3
	.byte	1
	.byte	1
	.byte	1
	.align	8
	.quad	.L109
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	1
	.byte	2
	.align	8
	.quad	.L102
	.word	18
	.word	2
	.word	1
	.word	3
	.byte	1
	.byte	1
	.align	8
	.align	4
.L135:
	.long	(.L137 - .) + -2147483648
	.long	37248
.L136:
	.ascii	"example.ml\0"
	.align	4
.L137:
	.long	(.L136 - .) + 0
	.ascii	"Example.bound\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
