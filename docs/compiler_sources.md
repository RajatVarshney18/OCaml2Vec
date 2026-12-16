# OCaml 4.14.2 source audit

Inspected the installed compiler-libs interfaces and the existing pinned source
tree at:

```text
/home/rajat18/.opam/4.14.2/lib/ocaml/compiler-libs/
/home/rajat18/.opam/4.14.2/.opam-switch/sources/ocaml-base-compiler.4.14.2/
```

The installed `cmm.mli` is byte-identical to the source tree's
`asmcomp/cmm.mli`. Upstream `optcompile.ml` and `asmgen.ml` were also read at
the 4.14.2 tag. The table links definitions used by the implementation; line
numbers refer to that version.

| Source | Verified definition / consequence |
|---|---|
| [asmcomp/cmm.mli](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/cmm.mli#L18) | `machtype_component = Val \| Addr \| Int \| Float`; machine types are arrays. `Val` covers valid OCaml values, including tagged integers; `Int` is not a source type. |
| [asmcomp/cmm.mli, operations and expressions](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/cmm.mli#L141) | Nullary `Caddi`; `Cop` has operation, argument list and debug info. `Cconst_int` has an `int` and debug info. `Cvar` has `Backend_var.t`. |
| [asmcomp/cmm.mli, functions/phrases](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/cmm.mli#L202) | `fundecl` has symbol, typed parameters, body, codegen/poll/debug fields, but no result-type field. Phrases are `Cfunction` or `Cdata`. |
| [asmcomp/cmm.mli, local binding](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/cmm.mli#L175) | Experiment 03: `Clet` holds a `Backend_var.With_provenance.t`, defining expression and body. It has no explicit machine-type field; `Clet_mut` is a separate constructor. |
| [middle_end/backend_var.mli](https://github.com/ocaml/ocaml/blob/4.14.2/middle_end/backend_var.mli) | Identity API and `With_provenance.var`; binding names alone are insufficient for lookup. |
| [driver/compile_common.mli](https://github.com/ocaml/ocaml/blob/4.14.2/driver/compile_common.mli) | `with_info`, `parse_impl`, `typecheck_impl`; warning against compiling multiple distinct units through repeated `with_info` calls. |
| [driver/optcompile.ml](https://github.com/ocaml/ocaml/blob/4.14.2/driver/optcompile.ml#L68) | Actual non-Flambda translation, simplification and middle-end setup. |
| [driver/optmaindriver.ml](https://github.com/ocaml/ocaml/blob/4.14.2/driver/optmaindriver.ml#L18) | Actual `Backend_intf.S` implementation and native-code flag. |
| [middle_end/closure/closure_middle_end.ml](https://github.com/ocaml/ocaml/blob/4.14.2/middle_end/closure/closure_middle_end.ml#L32) | Closure conversion and preallocated module block/constants. The extractor calls this implementation. |
| [asmcomp/asmgen.ml](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/asmgen.ml#L238) | `Cmmgen.compunit`, phrase generation and appended external-primitive reference data. |
| [asmcomp/cmmgen.ml](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/cmmgen.ml#L907) | `Paddint` lowers through `add_int_caml`. |
| [asmcomp/cmmgen.ml, immutable binding](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/cmmgen.ml#L1162) | The non-unboxed immutable binding case emits `Clet (id, cexp, transl_body env)`; mutable cases emit `Clet_mut`. |
| [asmcomp/cmm_helpers.ml](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/cmm_helpers.ml#L2218) | `add_int_caml` decrements the machine sum; `decr_int` at line 138 uses `add_const` with `-1`. |
| [asmcomp/cmm_helpers.ml, multiplication](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/cmm_helpers.ml#L2231) | Experiment 02: `mul_int_caml` decrements one tagged operand, untags the other, multiplies, then increments. `mul_int` emits `Cmuli` for the observed nonconstant case. `Cmmgen` dispatches `Pmulint` here at line 912. |
| [asmcomp/cmm_helpers.ml, untagging](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/cmm_helpers.ml#L238) | `untag_int` uses `asr_int` with count one, producing the observed `Casr`. The shift is arithmetic (signed). |
| [asmcomp/selectgen.ml, operation result types](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/selectgen.ml#L67) | `oper_result_type` classifies `Caddi`, `Cmuli`, and `Casr` as `typ_int`. This internal helper is not exported; the supported rule is reproduced explicitly. |
| [asmcomp/selectgen.ml, sequencing](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/selectgen.ml#L863) | Right-to-left evaluation machinery and effect-aware deferral; `emit_parts_list` at line 930 and `emit_tuple_not_flattened` at line 952. |
| [asmcomp/selectgen.ml, Clet evaluation](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/selectgen.ml#L635) | Evaluate `e1` in the current environment, then `e2` after `bind_let`. The tail-position case at line 1024 follows the same order. This grounds the lexical lowering rule. |
| [asmcomp/selectgen.ml, void](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/selectgen.ml#L658) | `Ctuple []` returns an empty register array. It is a zero-component machine result, not a source tuple allocation. |
| [asmcomp/selectgen.ml, Csequence](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/selectgen.ml#L740) | Evaluate the first expression, discard its registers, then evaluate the second in the original environment. The tail case at line 1082 follows the same order. |
| [asmcomp/cmm_helpers.ml, remove_unit](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/cmm_helpers.ml#L591) | `remove_unit` can introduce `Ctuple []` and `Csequence`; the expanded wildcard-binding case contains these forms. |
| [manual/src/refman/expr.etex, local bindings](https://github.com/ocaml/ocaml/blob/4.14.2/manual/src/refman/expr.etex#L470) | Source `let ... and ...` RHSs have unspecified evaluation order; their resulting bindings extend the environment for the body. The simultaneous-shadowing fixture verifies lookup of the outer parameter in another RHS. |
| [file_formats/cmt_format.mli](https://github.com/ocaml/ocaml/blob/4.14.2/file_formats/cmt_format.mli) | `read_cmt` and `Implementation` structured annotations. Used only for human inspection. |
| [typing/typedtree.mli](https://github.com/ocaml/ocaml/blob/4.14.2/typing/typedtree.mli) | Actual `Tstr_value`, `Tpat_var`, `Texp_function`, `Texp_apply`, `Texp_ident` and `Texp_let` shapes. The expanded suite also uses `Tpat_any`, `Tpat_alias` and `Texp_constant (Const_int ...)` for inspection. Only nonrecursive local bindings are handled. |

The optional earlier repository's [README](https://github.com/hghit-harshit/ocaml2vec/blob/main/README.md)
describes a patched-compiler binary dump workflow and a much broader TAC/CFG
and embedding pipeline, with a 5.5.1 entity inventory. Only its repository
listing and README were inspected; no claim of a full code compatibility audit
is made. No code was imported. Installed 4.14.2 APIs suffice for this milestone,
so that broader system and its compiler patches were unnecessary.

## Experiment 04 source audit

Inspected these definitions in the local pinned 4.14.2 source and compiler-libs:

| Source | Consequence |
|---|---|
| [asmcomp/cmm.mli](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/cmm.mli) | `Ccmpi of integer_comparison`; six predicates. `Cifthenelse` holds condition, then-debug, then-expression, else-debug, else-expression, final-debug, in that order. `Ccatch` and `Cexit` are separate constructors. |
| [asmcomp/selectgen.ml, result types](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/selectgen.ml#L67) | `Ccmpi` has `typ_int`, not a semantic boolean type. |
| [asmcomp/selectgen.ml, signed comparison](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/selectgen.ml#L477) | `Ccmpi` uses `Isigned`; predicate and operand order must be preserved. |
| [asmcomp/selectgen.ml, conditions](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/selectgen.ml#L519) | Comparison conditions can select direct tests; fallback uses `Itruetest`. Our research SSA keeps comparison computation explicit before `condbr`. |
| [asmcomp/amd64/emit.mlp, truth test](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/amd64/emit.mlp#L736) | `Itruetest` emits a zero test followed by `jne`: nonzero is true. |
| [asmcomp/selectgen.ml, Cifthenelse](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/selectgen.ml#L745) | Lower condition, emit distinct arm sequences, join result registers; tail-position handling also emits conditional control flow. |
| [asmcomp/selectgen.ml, join](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/selectgen.ml#L161) | Branch result registers use `ge_component`/`lub_component` to determine compatible joined types. Our phi replaces register moves into the joined result. |
| [asmcomp/cmm.ml, machine-type lattice](https://github.com/ocaml/ocaml/blob/4.14.2/asmcomp/cmm.ml#L31) | `Int < Val < Addr`, with `Float` separate. Our subset calls `Cmm.lub_component` only on scalar Int/Val: mixed branches join as Val. |
| [typing/typedtree.mli](https://github.com/ocaml/ocaml/blob/4.14.2/typing/typedtree.mli) | `Texp_ifthenelse` has an optional else expression; `Texp_construct` represents the observed `true` and `()` constants. Inspection only. |

The boolean-valued nested-condition fixture's actual Cmm demonstrates the
`Ccatch`/`Cexit` boundary; it is not generalized away or mistaken for an ordinary
value-producing conditional. No static-handler translation was introduced.

## Experiment 06 source audit

Inspected the local pinned 4.14.2 definitions:

- `asmcomp/cmm.mli:187`: Ccatch recursion flag, handler IDs/parameters/body/debug,
  followed by Cexit identity/arguments. The implemented subset has one
  nonrecursive handler and no exit arguments.
- `asmcomp/selectgen.ml:772–822`: handler environments, result joins and static
  exits; exit emission returns no result/fallthrough. `oper_result_type` gives
  Csubi and Clsl machine Int.
- `asmcomp/cmmgen.ml:831`: Pnot translation; lines 889–906 translate Psequand and
  Psequor using conditional continuations with tagged 1/3 constants.
- `asmcomp/cmm_helpers.ml:227`: tag_int. Lines 256–281 implement mk_not and emit
  Csubi 4 minus the tagged argument. The static-continuation helpers use Cexit.

Actual stock output and native execution corroborate the exact constructor
shapes, tags and short-circuit behavior used in the experiment.

## Experiment 07 source audit

Inspected local OCaml 4.14.2 cmm.mli for Cconst_natint, Calloc, Cadda and
Cload of memory_chunk * mutable_flag. cmm_helpers.ml:47 constructs the nativeint
header by shifting field count left ten bits and adding the tag; lines 622–628
compute field offsets using size_addr and emit Cload Word_val. selectgen.ml's
oper_result_type gives Calloc/Word_val loads Val and Cadda Addr; its Ialloc
emission allocates space and emits initialization stores for the supplied words.
The experiment retains that allocation as one original Calloc operation.

## Experiment 08 source audit

Reverified the existing OCaml 4.14.2 environment. Inspected installed
`compiler-libs/cmm.mli` for `Cswitch of expression * int array *
(expression * Debuginfo.t) array * Debuginfo.t` and Ccmpa's comparison payload.
Pinned `asmcomp/selectgen.ml:480` lowers Ccmpa through `Iunsigned`, while line 477
uses `Isigned` for Ccmpi. Lines 757–770 emit distinct switch case sequences and
join results, retaining the index table in Iswitch. Tail-position handling also
matches Cswitch at line 1097. Existing Capply lowering resolves direct symbol
targets without a separate recursion constructor.

Installed `typedtree.mli` documents computation patterns (Tpat_value's private
value-pattern wrapper and generic Tpat_or), Texp_match and guards. The readable
inspector follows those constructors; it does not annotate SSA with source types.

## Experiment 09 source audit

Inspected pinned OCaml 4.14.2 `lambda/translcore.ml:369–395` for record expression,
field access and field assignment translation. `lbl_pos` determines field access;
Record_unboxed returns the payload, while Record_float uses floating operations.
Lines 935–1023 distinguish ordinary allocation with kept/overridden fields,
constant records, unboxed payloads, floating layouts and large functional updates
that copy then update fields. `asmcomp/cmmgen.ml:462` handles Pmakeblock and line
798 handles Pfield. `cmm_helpers.ml:47` constructs nativeint block headers;
field_address/get_field at lines 622–628 supply offsets and Cload Word_val.

The observed boxed one-field source produces Cconst_natint 1024 and Calloc;
its explicitly unboxed counterpart produces only arithmetic. The actual mutation,
float-record and static-record boundaries preserve their stock Cmm and diagnostics.

## Experiment 10 — source audit for ordinary variants

Inspected the locally installed upstream 4.14.2 sources under
`~/.opam/4.14.2/.opam-switch/sources/ocaml-base-compiler.4.14.2/`:

- `lambda/translcore.ml:328–354`: Cstr_constant becomes an integer constant;
  Cstr_block becomes a constant block or Pmakeblock(tag, Immutable, shape);
  Cstr_unboxed uses its payload. Inline-record constructor payload is reused.
- `asmcomp/cmm_helpers.ml:650–659`: tag_offset is -size_int on little endian;
  get_tag uses Cload(Byte_unsigned, Mutable) over Cadda. The word-addressed
  alternative is not used on our amd64 target.
- `asmcomp/selectgen.ml:65–83`: Cload Word_val returns Val; byte loads return
  Int; Cand returns Int; Cadda returns Addr; Calloc returns Val.
- `asmcomp/selectgen.ml:774–830`: handlers bind typed parameter registers;
  exits evaluate arguments, transfer them and terminate; Addr exit arguments
  are forbidden. Our SSA uses predecessor phis instead of register moves.
- `runtime/caml/mlvalues.h`: header/tag layout and reserved runtime tags,
  starting at Lazy_tag 246. The ordinary block acceptance range is 0..245.

Actual stock Cmm fixtures cover immediate/block tests, tag switches, payload
loads, shared handler arguments, inline-record layouts and explicit unboxing.

## Experiment 11 — source audit for lists

Verified the existing compiler with ocamlopt -version/-config: upstream 4.14.2,
non-Flambda, amd64 Linux, 64-bit words and 63-bit integers. Inspected the pinned
local sources under ~/.opam/4.14.2/.opam-switch/sources/ocaml-base-compiler.4.14.2/:

- typing/predef.ml:216–220 declares list as the variant with [] (no arguments)
  and :: (element, recursive list) constructors.
- lambda/translcore.ml:328–352 lowers constant constructors to integers and block
  constructors to static constants or Pmakeblock; lists use this same path.
- asmcomp/cmmgen.ml:460–462 handles Pmakeblock, using the actual constructor tag
  and ordered payload operands. No separate list-specific Cmm opcode is involved.
- asmcomp/cmm_helpers.ml:622–628 maps field zero to the base pointer and field n
  to base+n*size_addr, then Cload Word_val. On this target tail offset is 8.
- The existing selectgen operand-order and direct-call rules apply unchanged.
  Actual fixtures confirm Cand for empty checks, recursive Capply and Calloc
  placement before/after recursion as appropriate.

The static-list boundary confirms returned Cconst_symbol; the partial-match
boundary confirms Craise. Neither is silently replaced by a supported operation.

## Experiment 12 — pinned source audit for reference effects

The existing OCaml 4.14.2 non-Flambda amd64 setup is retained. Source files under
~/.opam/4.14.2/.opam-switch/sources/ocaml-base-compiler.4.14.2/ were inspected:

- asmcomp/cmm.mli: Cstore carries memory_chunk and initialization_or_assignment;
  Clet_mut/Cassign are separate expression constructors.
- lambda/lambda.mli: Assignment, Heap_initialization and Root_initialization
  are distinct; this milestone accepts Assignment stores only.
- asmcomp/selectgen.ml: oper_result_type maps Cstore to typ_void, Word_int loads
  to Int, Word_val loads to Val and Capply to its original result payload.
- asmcomp/cmm_helpers.ml:630–631 set_field emits Cstore; 2130–2137 offsetref
  uses Word_int load/store and twice the source increment; 2189–2209 assignment_kind
  and setfield distinguish immediate stores from caml_modify/caml_initialize.
- lambda/simplif.ml:27 onward eliminate_ref converts suitable local references
  to mutable variables/assignments. The actual promoted-local fixture contains
  Clet_mut and Cassign; it remains unsupported rather than reconstructed as a cell.

Actual reference fixtures ground void direct-call support: the set body returns
unit (machine 1), but its discarded call uses a zero-component Capply result.

## Experiment 13 — source audit for local-reference promotion

Inspected the pinned OCaml 4.14.2 sources under
~/.opam/4.14.2/.opam-switch/sources/ocaml-base-compiler.4.14.2/:

- lambda/simplif.ml:23–52 eliminate_ref maps field-zero reads to Lmutvar,
  assignments to Lassign, and incr/decr to assignments using Poffsetint. Escaping
  references or capture by a function raise Real_reference inside the compiler's
  analysis and prevent this optimization.
- asmcomp/cmm.mli:176–180: Clet_mut carries binding, machtype, initializer and
  body; Cassign carries the mutable identity and RHS and must target Clet_mut.
- asmcomp/selectgen.ml:640–659: mutable definitions bind registers, assignments
  move RHS values into those registers and produce zero components.
- asmcomp/selectgen.ml:857–862: bind_let_mut allocates registers of the declared
  type and moves initializer results into them. Actual fixtures initialize an
  Int local from a Val parameter; our SSA keeps existing operand types and joins.
- asmcomp/selectgen.ml:864 onward explicitly documents right-to-left evaluation.

Main actual Cmm has Clet_mut r:int, Cassign and Caddi; no allocation/load/store.
The while-loop boundary demonstrates recursive Ccatch, requiring a later cyclic
SSA extension. No runtime exception lowering was added in this milestone.

## Experiment 14 source audit

Inspected the installed pinned source tree (not a newer online version):

- `asmcomp/cmm.mli:160,195`: `Craise of Lambda.raise_kind` and
  `Ctrywith of expression * Backend_var.With_provenance.t * expression * Debuginfo.t`.
- `asmcomp/selectgen.ml:86,666–674`: Craise has void result, moves its operand into
  the exception bucket, emits `Iraise k`, and supplies no normal continuation.
- `asmcomp/selectgen.ml:829–841`: the handler binds the exception bucket as Val;
  normal body and handler results join.
- `asmcomp/selectgen.ml:312–378,863–965`: syntactic simplicity, effects/coeffects,
  operand staging and final right-to-left evaluation. Cvar has no coeffect even
  for mutable local registers. This finding motivated `lib/cmm_arguments.ml`.
- `asmcomp/cmmgen.ml:607`: source try/with lowers directly to Ctrywith.
- `lambda/lambda.mli`: Raise_regular, Raise_reraise and Raise_notrace.
- `asmcomp/compilenv.mli`: `make_symbol None` provides the current module root;
  the translator accepts it only through the caller-supplied data-symbol context.

Actual stock output confirms built-in exception table loads, custom descriptor
root stores, ordinary tag-0 payload allocation, identity comparisons and reraises.
The test runtime examines structured module-entry expressions to locate custom
slots; module entry and its descriptor allocation remain outside translation.

## Experiment 15 source audit — closures

Reverified OCaml 4.14.2, non-Flambda amd64 Linux, word_size 64 and int_size 63.
Inspected the installed pinned sources and compiler-libs interfaces:

- `asmcomp/cmmgen.ml:378–408`: Uclosure becomes Calloc, with code/info words,
  optional curry/direct entries, infix headers for groups, and captured values.
- `asmcomp/cmm_helpers.ml:73–88`: closure_info places arity in the high eight bits
  and startenv in the remaining bits above the low tag bit.
- `runtime/caml/mlvalues.h:244–261`: Closure_tag 247, Code_val field 0,
  Closinfo_val field 1, Arity_closinfo and Start_env_closinfo definitions.
- `asmcomp/cmm.mli:210–230`: structured Cdata items (Cint, Cdefine_symbol,
  Csymbol_address) used to extract static unary closures without text parsing.
- `asmcomp/cmm_helpers.ml:apply_function_body`: a unary application loads the
  closure's code and supplies the argument followed by the closure itself.
- `asmcomp/cmm_helpers.ml:2733–2760`: static closure layout and info words.

Actual stock dumps confirm dynamic header 3319 (three fields/tag 247), info
72057594037927941 (arity 1/startenv 2), capture offset 16, and a Cload Word_val
followed by Capply with both user argument and environment. Static no-capture
closures use header 3063 with black color bits; their code may omit the unused
environment formal. Native tests cover that calling convention explicitly.

## Experiment 16 — currying and partial application

In pinned asmcomp/cmm_helpers.ml see apply_function_body around 1795 for
arity dispatch, final_curry_function and intermediate_curry_functions around
1954–2060 for saved arguments and shortcuts, and generic_functions around
2090 for unit requests. The installed cmm_helpers.mli exports generic_functions
and compilenv.mli exports current_unit_infos. Passing true suppresses default
apply helpers that would otherwise be added independently of the unit.
asmcomp/cmmgen.ml around 378–408 supplies dynamic code/info/direct fields.

## Experiments 17 and 18 — higher-order functions and polymorphism

The installed OCaml 4.14.2 lambda/translcore.ml handles Texp_ident,
Texp_let and Texp_apply around lines 254–309. The pinned Cmm and closure
conventions audited for Experiments 15–16 still apply. Compare the actual
[callback Cmm](../experiments/17_higher_order_functions/dumps/cmm/pretty/camlExample__apply_twice_267.txt)
with the [identity caller](../experiments/18_polymorphism/dumps/cmm/pretty/example_expression.txt).
The latter supplies two representations to one code symbol. The saved
Typedtree evidence is for inspection only.

## Experiments 19–21 · OCaml 4.14.2

* `typing/typedtree.mli` defines Tstr_module, Tmod_constraint, Tmod_structure,
  Texp_array, Texp_while and Texp_for. Compare the exposed signature in
  [Experiment 19](../experiments/19_abstract_types/dumps/typedtree/inferred.txt)
  with the make and read function bodies in its [Cmm](../experiments/19_abstract_types/dumps/cmm/raw/example.txt).
* `asmcomp/cmm_helpers.ml` lines 680–747 describe shifted lengths and
  indexing from tagged offsets. Lines 824–829 implement make_checkbound,
  including constant-index folding. `asmcomp/selectgen.ml` assigns typ_void
  to Ccheckbound. See [Experiment 20](../experiments/20_arrays/WALKTHROUGH.md).
* `asmcomp/cmmgen.ml` from lines 624 and 636 lowers Uwhile and Ufor.
  `asmcomp/cmm_helpers.ml` lines 320–324 implement create_loop via a
  recursive Ccatch and matching Cexit. See the [while](../experiments/21_loops/WALKTHROUGH.md)
  and [for](../experiments/21_loops/cases/01_for/WALKTHROUGH.md) dumps.
