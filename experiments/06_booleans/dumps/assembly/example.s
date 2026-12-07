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
	.quad	camlExample__greater_equal_312
	.data
	.align	8
	.quad	3063
camlExample__8:
	.quad	camlExample__positive_316
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__7:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__and_call_319
	.data
	.align	8
	.quad	4087
camlExample__6:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__or_call_323
	.data
	.align	8
	.quad	4087
camlExample__5:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compare_and_327
	.data
	.align	8
	.quad	4087
camlExample__4:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compare_or_331
	.data
	.align	8
	.quad	3063
camlExample__3:
	.quad	camlExample__constant_false_335
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__20:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__conjunction_267
	.data
	.align	8
	.quad	3063
camlExample__2:
	.quad	camlExample__constant_true_338
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__19:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__disjunction_271
	.data
	.align	8
	.quad	3063
camlExample__18:
	.quad	camlExample__negate_275
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__17:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__choose_278
	.data
	.align	8
	.quad	4087
camlExample__16:
	.quad	caml_curry3
	.quad	0x300000000000007
	.quad	camlExample__nested_282
	.data
	.align	8
	.quad	4087
camlExample__15:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__bound_287
	.data
	.align	8
	.quad	4087
camlExample__14:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__equal_292
	.data
	.align	8
	.quad	4087
camlExample__13:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__unequal_296
	.data
	.align	8
	.quad	4087
camlExample__12:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__less_300
	.data
	.align	8
	.quad	4087
camlExample__11:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__less_equal_304
	.data
	.align	8
	.quad	4087
camlExample__10:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__greater_308
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__boolean_condition_341
	.data
	.align	8
	.quad	21248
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
	.globl	camlExample__conjunction_267
camlExample__conjunction_267:
	.cfi_startproc
.L101:
	cmpq	$1, %rax
	je	.L100
	movq	%rbx, %rax
	ret
	.align	4
.L100:
	movl	$1, %eax
	ret
	.cfi_endproc
	.type camlExample__conjunction_267,@function
	.size camlExample__conjunction_267,. - camlExample__conjunction_267
	.text
	.align	16
	.globl	camlExample__disjunction_271
camlExample__disjunction_271:
	.cfi_startproc
.L103:
	cmpq	$1, %rax
	jne	.L102
	movq	%rbx, %rax
	ret
	.align	4
.L102:
	movl	$3, %eax
	ret
	.cfi_endproc
	.type camlExample__disjunction_271,@function
	.size camlExample__disjunction_271,. - camlExample__disjunction_271
	.text
	.align	16
	.globl	camlExample__negate_275
camlExample__negate_275:
	.cfi_startproc
.L104:
	movq	%rax, %rbx
	movl	$4, %eax
	subq	%rbx, %rax
	ret
	.cfi_endproc
	.type camlExample__negate_275,@function
	.size camlExample__negate_275,. - camlExample__negate_275
	.text
	.align	16
	.globl	camlExample__choose_278
camlExample__choose_278:
	.cfi_startproc
.L106:
	cmpq	$1, %rax
	je	.L105
	movq	%rbx, %rax
	ret
	.align	4
.L105:
	movl	$4, %eax
	subq	%rbx, %rax
	ret
	.cfi_endproc
	.type camlExample__choose_278,@function
	.size camlExample__choose_278,. - camlExample__choose_278
	.text
	.align	16
	.globl	camlExample__nested_282
camlExample__nested_282:
	.cfi_startproc
.L109:
	cmpq	$1, %rax
	je	.L108
	cmpq	$1, %rbx
	jne	.L107
.L108:
	movq	%rdi, %rax
	ret
	.align	4
.L107:
	movl	$3, %eax
	ret
	.cfi_endproc
	.type camlExample__nested_282,@function
	.size camlExample__nested_282,. - camlExample__nested_282
	.text
	.align	16
	.globl	camlExample__bound_287
camlExample__bound_287:
	.cfi_startproc
.L112:
	cmpq	$1, %rax
	jne	.L110
.L111:
	movl	$1, %ebx
.L110:
	movl	$4, %eax
	subq	%rbx, %rax
	ret
	.cfi_endproc
	.type camlExample__bound_287,@function
	.size camlExample__bound_287,. - camlExample__bound_287
	.text
	.align	16
	.globl	camlExample__equal_292
camlExample__equal_292:
	.cfi_startproc
.L113:
	cmpq	%rbx, %rax
	sete	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__equal_292,@function
	.size camlExample__equal_292,. - camlExample__equal_292
	.text
	.align	16
	.globl	camlExample__unequal_296
camlExample__unequal_296:
	.cfi_startproc
.L114:
	cmpq	%rbx, %rax
	setne	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__unequal_296,@function
	.size camlExample__unequal_296,. - camlExample__unequal_296
	.text
	.align	16
	.globl	camlExample__less_300
camlExample__less_300:
	.cfi_startproc
.L115:
	cmpq	%rbx, %rax
	setl	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__less_300,@function
	.size camlExample__less_300,. - camlExample__less_300
	.text
	.align	16
	.globl	camlExample__less_equal_304
camlExample__less_equal_304:
	.cfi_startproc
.L116:
	cmpq	%rbx, %rax
	setle	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__less_equal_304,@function
	.size camlExample__less_equal_304,. - camlExample__less_equal_304
	.text
	.align	16
	.globl	camlExample__greater_308
camlExample__greater_308:
	.cfi_startproc
.L117:
	cmpq	%rbx, %rax
	setg	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__greater_308,@function
	.size camlExample__greater_308,. - camlExample__greater_308
	.text
	.align	16
	.globl	camlExample__greater_equal_312
camlExample__greater_equal_312:
	.cfi_startproc
.L118:
	cmpq	%rbx, %rax
	setge	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__greater_equal_312,@function
	.size camlExample__greater_equal_312,. - camlExample__greater_equal_312
	.text
	.align	16
	.globl	camlExample__positive_316
camlExample__positive_316:
	.cfi_startproc
.L119:
	cmpq	$1, %rax
	setg	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	ret
	.cfi_endproc
	.type camlExample__positive_316,@function
	.size camlExample__positive_316,. - camlExample__positive_316
	.text
	.align	16
	.globl	camlExample__and_call_319
camlExample__and_call_319:
	.cfi_startproc
.L121:
	cmpq	$1, %rax
	je	.L120
	movq	%rbx, %rax
	jmp	camlExample__positive_316@PLT
	.align	4
.L120:
	movl	$1, %eax
	ret
	.cfi_endproc
	.type camlExample__and_call_319,@function
	.size camlExample__and_call_319,. - camlExample__and_call_319
	.text
	.align	16
	.globl	camlExample__or_call_323
camlExample__or_call_323:
	.cfi_startproc
.L123:
	cmpq	$1, %rax
	jne	.L122
	movq	%rbx, %rax
	jmp	camlExample__positive_316@PLT
	.align	4
.L122:
	movl	$3, %eax
	ret
	.cfi_endproc
	.type camlExample__or_call_323,@function
	.size camlExample__or_call_323,. - camlExample__or_call_323
	.text
	.align	16
	.globl	camlExample__compare_and_327
camlExample__compare_and_327:
	.cfi_startproc
.L125:
	cmpq	%rbx, %rax
	jge	.L124
	cmpq	$1, %rax
	setg	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	ret
	.align	4
.L124:
	movl	$1, %eax
	ret
	.cfi_endproc
	.type camlExample__compare_and_327,@function
	.size camlExample__compare_and_327,. - camlExample__compare_and_327
	.text
	.align	16
	.globl	camlExample__compare_or_331
camlExample__compare_or_331:
	.cfi_startproc
.L127:
	cmpq	%rbx, %rax
	jl	.L126
	cmpq	$1, %rbx
	setg	%al
	movzbq	%al, %rax
	leaq	1(%rax,%rax), %rax
	ret
	.align	4
.L126:
	movl	$3, %eax
	ret
	.cfi_endproc
	.type camlExample__compare_or_331,@function
	.size camlExample__compare_or_331,. - camlExample__compare_or_331
	.text
	.align	16
	.globl	camlExample__constant_false_335
camlExample__constant_false_335:
	.cfi_startproc
.L128:
	movl	$1, %eax
	ret
	.cfi_endproc
	.type camlExample__constant_false_335,@function
	.size camlExample__constant_false_335,. - camlExample__constant_false_335
	.text
	.align	16
	.globl	camlExample__constant_true_338
camlExample__constant_true_338:
	.cfi_startproc
.L129:
	movl	$3, %eax
	ret
	.cfi_endproc
	.type camlExample__constant_true_338,@function
	.size camlExample__constant_true_338,. - camlExample__constant_true_338
	.text
	.align	16
	.globl	camlExample__boolean_condition_341
camlExample__boolean_condition_341:
	.cfi_startproc
.L133:
	cmpq	%rbx, %rax
	jge	.L132
	cmpq	$1, %rax
	je	.L130
	jmp	.L131
	.align	4
.L132:
	cmpq	$1, %rbx
	je	.L130
.L131:
	sarq	$1, %rbx
	decq	%rax
	imulq	%rbx, %rax
	incq	%rax
	ret
	.align	4
.L130:
	leaq	-1(%rax,%rbx), %rax
	ret
	.cfi_endproc
	.type camlExample__boolean_condition_341,@function
	.size camlExample__boolean_condition_341,. - camlExample__boolean_condition_341
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L134:
	movq	camlExample__20@GOTPCREL(%rip), %rax
	movq	camlExample@GOTPCREL(%rip), %rbx
	movq	%rax, (%rbx)
	movq	camlExample__19@GOTPCREL(%rip), %rax
	movq	%rax, 8(%rbx)
	movq	camlExample__18@GOTPCREL(%rip), %rax
	movq	%rax, 16(%rbx)
	movq	camlExample__17@GOTPCREL(%rip), %rax
	movq	%rax, 24(%rbx)
	movq	camlExample__16@GOTPCREL(%rip), %rax
	movq	%rax, 32(%rbx)
	movq	camlExample__15@GOTPCREL(%rip), %rax
	movq	%rax, 40(%rbx)
	movq	camlExample__14@GOTPCREL(%rip), %rax
	movq	%rax, 48(%rbx)
	movq	camlExample__13@GOTPCREL(%rip), %rax
	movq	%rax, 56(%rbx)
	movq	camlExample__12@GOTPCREL(%rip), %rax
	movq	%rax, 64(%rbx)
	movq	camlExample__11@GOTPCREL(%rip), %rax
	movq	%rax, 72(%rbx)
	movq	camlExample__10@GOTPCREL(%rip), %rax
	movq	%rax, 80(%rbx)
	movq	camlExample__9@GOTPCREL(%rip), %rax
	movq	%rax, 88(%rbx)
	movq	camlExample__8@GOTPCREL(%rip), %rax
	movq	%rax, 96(%rbx)
	movq	camlExample__7@GOTPCREL(%rip), %rax
	movq	%rax, 104(%rbx)
	movq	camlExample__6@GOTPCREL(%rip), %rax
	movq	%rax, 112(%rbx)
	movq	camlExample__5@GOTPCREL(%rip), %rax
	movq	%rax, 120(%rbx)
	movq	camlExample__4@GOTPCREL(%rip), %rax
	movq	%rax, 128(%rbx)
	movq	camlExample__3@GOTPCREL(%rip), %rax
	movq	%rax, 136(%rbx)
	movq	camlExample__2@GOTPCREL(%rip), %rax
	movq	%rax, 144(%rbx)
	movq	camlExample__1@GOTPCREL(%rip), %rax
	movq	%rax, 152(%rbx)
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
	.quad	0
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
