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
camlExample__9:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__add_267
	.data
	.align	8
	.quad	3063
camlExample__8:
	.quad	camlExample__square_271
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__7:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__direct_274
	.data
	.align	8
	.quad	4087
camlExample__6:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__nested_278
	.data
	.align	8
	.quad	4087
camlExample__5:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__bound_282
	.data
	.align	8
	.quad	4087
camlExample__4:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__branches_287
	.data
	.align	8
	.quad	4087
camlExample__3:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__operands_291
	.data
	.align	8
	.quad	4087
camlExample__2:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__discarded_295
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__constants_299
	.data
	.align	8
	.quad	9984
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
	.data
	.align	8
	.globl	camlExample__gc_roots
camlExample__gc_roots:
	.quad	camlExample
	.quad	0
	.text
	.align	16
	.globl	camlExample__add_267
camlExample__add_267:
	.cfi_startproc
.L100:
	leaq	-1(%rax,%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__add_267,@function
	.size camlExample__add_267,. - camlExample__add_267
	.text
	.align	16
	.globl	camlExample__square_271
camlExample__square_271:
	.cfi_startproc
.L101:
	movq	%rax, %rbx
	sarq	$1, %rbx
	decq	%rax
	imulq	%rbx, %rax
	incq	%rax
	ret
	.cfi_endproc
	.type camlExample__square_271,@function
	.size camlExample__square_271,. - camlExample__square_271
	.text
	.align	16
	.globl	camlExample__direct_274
camlExample__direct_274:
	.cfi_startproc
.L102:
	jmp	camlExample__add_267@PLT
	.cfi_endproc
	.type camlExample__direct_274,@function
	.size camlExample__direct_274,. - camlExample__direct_274
	.text
	.align	16
	.globl	camlExample__nested_278
camlExample__nested_278:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L103:
	call	camlExample__add_267@PLT
.L104:
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__square_271@PLT
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__nested_278,@function
	.size camlExample__nested_278,. - camlExample__nested_278
	.text
	.align	16
	.globl	camlExample__bound_282
camlExample__bound_282:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L105:
	call	camlExample__add_267@PLT
.L106:
	movq	%rax, %rbx
	sarq	$1, %rbx
	decq	%rax
	imulq	%rbx, %rax
	incq	%rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__bound_282,@function
	.size camlExample__bound_282,. - camlExample__bound_282
	.text
	.align	16
	.globl	camlExample__branches_287
camlExample__branches_287:
	.cfi_startproc
.L108:
	cmpq	%rbx, %rax
	jge	.L107
	jmp	camlExample__add_267@PLT
	.align	4
.L107:
	jmp	camlExample__square_271@PLT
	.cfi_endproc
	.type camlExample__branches_287,@function
	.size camlExample__branches_287,. - camlExample__branches_287
	.text
	.align	16
	.globl	camlExample__operands_291
camlExample__operands_291:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L109:
	movq	%rax, (%rsp)
	movq	%rbx, %rax
	call	camlExample__square_271@PLT
.L110:
	movq	%rax, 8(%rsp)
	movq	(%rsp), %rax
	call	camlExample__square_271@PLT
.L111:
	movq	8(%rsp), %rbx
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	jmp	camlExample__add_267@PLT
	.cfi_adjust_cfa_offset 24
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__operands_291,@function
	.size camlExample__operands_291,. - camlExample__operands_291
	.text
	.align	16
	.globl	camlExample__discarded_295
camlExample__discarded_295:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_adjust_cfa_offset 24
.L112:
	movq	%rax, (%rsp)
	movq	%rbx, 8(%rsp)
	call	camlExample__square_271@PLT
.L113:
	movq	(%rsp), %rax
	movq	8(%rsp), %rbx
	addq	$24, %rsp
	.cfi_adjust_cfa_offset -24
	jmp	camlExample__add_267@PLT
	.cfi_adjust_cfa_offset 24
	.cfi_adjust_cfa_offset -24
	.cfi_endproc
	.type camlExample__discarded_295,@function
	.size camlExample__discarded_295,. - camlExample__discarded_295
	.text
	.align	16
	.globl	camlExample__constants_299
camlExample__constants_299:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L114:
	movq	%rbx, (%rsp)
	movl	$15, %ebx
	call	camlExample__add_267@PLT
.L115:
	movq	(%rsp), %rbx
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	camlExample__add_267@PLT
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__constants_299,@function
	.size camlExample__constants_299,. - camlExample__constants_299
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L116:
	movq	camlExample__9@GOTPCREL(%rip), %rax
	movq	camlExample@GOTPCREL(%rip), %rbx
	movq	%rax, (%rbx)
	movq	camlExample__8@GOTPCREL(%rip), %rax
	movq	%rax, 8(%rbx)
	movq	camlExample__7@GOTPCREL(%rip), %rax
	movq	%rax, 16(%rbx)
	movq	camlExample__6@GOTPCREL(%rip), %rax
	movq	%rax, 24(%rbx)
	movq	camlExample__5@GOTPCREL(%rip), %rax
	movq	%rax, 32(%rbx)
	movq	camlExample__4@GOTPCREL(%rip), %rax
	movq	%rax, 40(%rbx)
	movq	camlExample__3@GOTPCREL(%rip), %rax
	movq	%rax, 48(%rbx)
	movq	camlExample__2@GOTPCREL(%rip), %rax
	movq	%rax, 56(%rbx)
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	%rax, 64(%rbx)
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
	.quad	6
	.quad	.L115
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L117 - .) + 0
	.align	8
	.quad	.L113
	.word	33
	.word	2
	.word	0
	.word	8
	.align	4
	.long	(.L118 - .) + 0
	.align	8
	.quad	.L111
	.word	33
	.word	1
	.word	8
	.align	4
	.long	(.L119 - .) + 0
	.align	8
	.quad	.L110
	.word	33
	.word	1
	.word	0
	.align	4
	.long	(.L120 - .) + 0
	.align	8
	.quad	.L106
	.word	17
	.word	0
	.align	4
	.long	(.L121 - .) + 0
	.align	8
	.quad	.L104
	.word	17
	.word	0
	.align	4
	.long	(.L122 - .) + 0
	.align	8
	.align	4
.L118:
	.long	(.L124 - .) + -1879048192
	.long	33216
	.align	4
.L119:
	.long	(.L125 - .) + -2080374784
	.long	29040
	.align	4
.L122:
	.long	(.L126 - .) + -2080374784
	.long	16768
	.align	4
.L117:
	.long	(.L127 - .) + -2080374784
	.long	37248
	.align	4
.L120:
	.long	(.L125 - .) + -1342177280
	.long	29216
	.align	4
.L121:
	.long	(.L128 - .) + 2080374784
	.long	20864
.L123:
	.ascii	"example.ml\0"
	.align	4
.L126:
	.long	(.L123 - .) + 0
	.ascii	"Example.nested\0"
	.align	4
.L125:
	.long	(.L123 - .) + 0
	.ascii	"Example.operands\0"
	.align	4
.L128:
	.long	(.L123 - .) + 0
	.ascii	"Example.bound\0"
	.align	4
.L127:
	.long	(.L123 - .) + 0
	.ascii	"Example.constants\0"
	.align	4
.L124:
	.long	(.L123 - .) + 0
	.ascii	"Example.discarded\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
