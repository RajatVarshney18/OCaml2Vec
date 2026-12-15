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
	.quad	camlExample__apply_twice_267
	.data
	.align	8
	.quad	3063
camlExample__2:
	.quad	camlExample__increment_271
	.quad	0x100000000000005
	.data
	.align	8
	.quad	4087
camlExample__1:
	.quad	caml_curry2
	.quad	0x200000000000007
	.quad	camlExample__compute_274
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
	.globl	camlExample__apply_twice_267
camlExample__apply_twice_267:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L100:
	movq	%rax, %rdi
	movq	%rdi, (%rsp)
	movq	%rbx, %rax
	cmpq	(%r14), %r15
	jbe	.L101
.L102:
	movq	(%rdi), %rsi
	movq	%rdi, %rbx
	call	*%rsi
.L104:
	movq	(%rsp), %rbx
	movq	(%rbx), %rdi
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	jmp	*%rdi
	.cfi_adjust_cfa_offset 8
.L101:
	call	caml_call_gc@PLT
.L103:
	jmp	.L102
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__apply_twice_267,@function
	.size camlExample__apply_twice_267,. - camlExample__apply_twice_267
	.text
	.align	16
	.globl	camlExample__increment_271
camlExample__increment_271:
	.cfi_startproc
.L105:
	addq	$2, %rax
	ret
	.cfi_endproc
	.type camlExample__increment_271,@function
	.size camlExample__increment_271,. - camlExample__increment_271
	.text
	.align	16
	.globl	camlExample__compute_274
camlExample__compute_274:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_adjust_cfa_offset 8
.L106:
	movq	%rax, %rdi
	movq	%rbx, (%rsp)
	movq	camlExample@GOTPCREL(%rip), %rax
	movq	8(%rax), %rax
	movq	%rdi, %rbx
	call	camlExample__apply_twice_267@PLT
.L107:
	movq	(%rsp), %rbx
	addq	%rbx, %rax
	decq	%rax
	addq	$8, %rsp
	.cfi_adjust_cfa_offset -8
	ret
	.cfi_adjust_cfa_offset 8
	.cfi_adjust_cfa_offset -8
	.cfi_endproc
	.type camlExample__compute_274,@function
	.size camlExample__compute_274,. - camlExample__compute_274
	.text
	.align	16
	.globl	camlExample__entry
camlExample__entry:
	.cfi_startproc
.L108:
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
	.quad	3
	.quad	.L107
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L109 - .) + 0
	.align	8
	.quad	.L104
	.word	17
	.word	1
	.word	0
	.align	4
	.long	(.L110 - .) + 0
	.align	8
	.quad	.L103
	.word	18
	.word	3
	.word	0
	.word	1
	.word	5
	.byte	0
	.align	8
	.align	4
.L109:
	.long	(.L112 - .) + -1543503872
	.long	16672
	.align	4
.L110:
	.long	(.L113 - .) + -1342177280
	.long	4720
.L111:
	.ascii	"example.ml\0"
	.align	4
.L113:
	.long	(.L111 - .) + 0
	.ascii	"Example.apply_twice\0"
	.align	4
.L112:
	.long	(.L111 - .) + 0
	.ascii	"Example.compute\0"
	.align	8
	.size camlExample__frametable,. - camlExample__frametable
	.section .note.GNU-stack,"",%progbits
