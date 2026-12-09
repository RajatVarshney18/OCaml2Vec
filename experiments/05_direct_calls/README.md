# Experiment 05 — Direct scalar calls

Verified with the existing OCaml 4.14.2, non-Flambda, amd64 compiler.
Run `./experiments/05_direct_calls/generate_ir.sh` from the root; `dune runtest`
also runs the native integration test in an isolated directory.

## Source and coverage

```ocaml
let[@inline never] add x y = x + y
let[@inline never] square x = x * x
let direct x y = add x y
let nested x y = square (add x y)
let bound x y = let n = add x y in n * n
let branches x y = if x < y then add x y else square x
let operands x y = add (square x) (square y)
let discarded x y = let _ = square x in add x y
let constants x y = add (add x 7) y
```

`[@inline never]` deliberately keeps the helper calls visible in actual Cmm.
This is a valid compiler attribute, not a translator workaround or fabricated
IR. The selected helpers and callers are translated individually. Module entry,
closure data and initialization remain omitted.

Supported cases: one and two arguments, direct return, nested result as argument,
call result bound and reused, calls in conditional arms, calls in both argument
positions, and literal arguments. Both helper bodies are included in SSA.
`discarded` is a deliberate unsupported boundary: the compiler emits
`Capply typ_void` for the unused result. No SSA is fabricated for this function.
This suite is not all possible OCaml applications: indirect calls, partial
application, closures, recursion, exceptions, external calls, float and
multi-component/void results remain outside the validated milestone.

## New rules

- A direct application is `Cop (Capply result_type, Cconst_symbol (callee, dbg)
  :: arguments, call_dbg)`. Operand zero is the callee, not the first argument.
- Preserve the exact symbol and debug payload as `Ssa.Symbol`. Symbols are
  accepted only in direct-callee position, never as arbitrary scalar values.
- Lower argument expressions right to left while preserving argument positions.
  The existing recursive lowering handles nested calls and branches in expressions.
- Emit the unchanged `Capply` constructor and its original result-type payload.
  Unlike arithmetic, its result type comes from that payload, typically `Val`.
  SSA prints the type once, as `{mach_type: val}` on the result definition.
  The original `Capply` payload remains stored internally and is checked against
  that result type; comparison predicates remain visible as separate attributes.
- Bindings alias call results using the existing environment. Branches merge
  them using the existing phi rule. A tail-position application is represented
  by `Capply` followed by `ret`; native tail-call optimization is not modeled.
- The validator checks direct-symbol position, scalar arguments, result payload
  and definition use. It does not resolve symbols or validate cross-function
  signatures. The native compiler and the fixture evaluator supply those checks
  for this closed example. A callee's lowered arithmetic body can have `Int`
  result while its caller uses the original `Capply Val` convention; no cast or
  semantic inference is invented.

Source grounding: OCaml 4.14.2 `asmcomp/cmm.mli` defines `Capply of machtype`;
`selectgen.ml:68` returns that payload in `oper_result_type`; lines 440–442
recognize a leading `Cconst_symbol` as a direct call; `emit_parts_list` and
`emit_tuple_not_flattened` explicitly traverse arguments right to left.
These files were inspected in the existing pinned compiler source tree.

## Worked nested call

```ocaml
let nested x y = square (add x y)
```

Actual generated SSA:

```text
define @camlExample__nested_278(%x_280 {mach_type: val}, %y_281 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: val} = Capply @camlExample__add_267, %x_280, %y_281
    %t1 {mach_type: val} = Capply @camlExample__square_271, %t0
    ret %t1
}
```

First call `add`, then pass that result to `square`. For source inputs 2 and 3,
`add` returns tagged 11 (source 5), and `square` returns tagged 51 (source 25).
Neither call introduces an extra tag adjustment; the helper Cmm bodies already
perform the necessary arithmetic.

## Validation and artifacts

The generation script produces actual parse/typed trees, Lambda, Clambda, Cmm,
Linear, assembly and `.cmt`, and per-function SSA and nested pretty Cmm.
Extracted Cmm matches the stock dump. Every supported function is regenerated
in a second process and compared against the first SSA output.

7,700 native/Cmm/SSA comparisons passed: seven binary functions, each with 100
boundary pairs and 1,000 seeded random pairs. Native results and both interpreters
agree, including overflow. Executed operation traces match across calls; a
separate assertion checks the right-to-left nested-call order. Four rejection
checks cover void and float results, indirect targets and symbols used as values.
Earlier tests still pass. Total native comparisons: 42,700.

Call evaluation in the test harness resolves the actual extracted helper bodies;
it does not substitute hard-coded source arithmetic for calls. This is evidence
for the selected pure scalar call graph, not a proof of arbitrary effects or
whole-module equivalence. General void-call emission needs a resultless SSA
instruction form and is left as an explicit next decision.

Semantic enrichment and embeddings remain deferred. Stop here for review.

## Complete supported output

### camlExample__add_267

Actual nested Cmm:

```text
Cop (Caddi,
  [Cop (Caddi,
     [Cvar x/269; Cvar y/270],
     dbg);
   Cconst_int (-1, dbg)],
  dbg)
```

SSA:

```text
define @camlExample__add_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    ret %t1
}
```

### camlExample__bound_282

Actual nested Cmm:

```text
Clet (n/286,
  Cop (Capply val,
    [Cconst_symbol ("camlExample__add_267", dbg);
     Cvar x/284;
     Cvar y/285],
    dbg),
  Cop (Caddi,
    [Cop (Cmuli,
       [Cop (Caddi,
          [Cvar n/286; Cconst_int (-1, dbg)],
          dbg);
        Cop (Casr,
          [Cvar n/286; Cconst_int (1, dbg)],
          dbg)],
       dbg);
     Cconst_int (1, dbg)],
    dbg))
```

SSA:

```text
define @camlExample__bound_282(%x_284 {mach_type: val}, %y_285 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: val} = Capply @camlExample__add_267, %x_284, %y_285
    %t1 {mach_type: int} = Casr %t0, 1
    %t2 {mach_type: int} = Caddi %t0, -1
    %t3 {mach_type: int} = Cmuli %t2, %t1
    %t4 {mach_type: int} = Caddi %t3, 1
    ret %t4
}
```

### camlExample__branches_287

Actual nested Cmm:

```text
Cifthenelse (
  Cop (Ccmpi Clt,
    [Cvar x/289; Cvar y/290],
    dbg),
  dbg,
  Cop (Capply val,
    [Cconst_symbol ("camlExample__add_267", dbg);
     Cvar x/289;
     Cvar y/290],
    dbg),
  dbg,
  Cop (Capply val,
    [Cconst_symbol ("camlExample__square_271", dbg);
     Cvar x/289],
    dbg),
  dbg)
```

SSA:

```text
define @camlExample__branches_287(%x_289 {mach_type: val}, %y_290 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Clt] %x_289, %y_290
    condbr %t0, b1, b2
b1:
    %t1 {mach_type: val} = Capply @camlExample__add_267, %x_289, %y_290
    br b3
b2:
    %t2 {mach_type: val} = Capply @camlExample__square_271, %x_289
    br b3
b3:
    %t3 {mach_type: val} = phi [b1: %t1], [b2: %t2]
    ret %t3
}
```

### camlExample__constants_299

Actual nested Cmm:

```text
Cop (Capply val,
  [Cconst_symbol ("camlExample__add_267", dbg);
   Cop (Capply val,
     [Cconst_symbol ("camlExample__add_267", dbg);
      Cvar x/301;
      Cconst_int (15, dbg)],
     dbg);
   Cvar y/302],
  dbg)
```

SSA:

```text
define @camlExample__constants_299(%x_301 {mach_type: val}, %y_302 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: val} = Capply @camlExample__add_267, %x_301, 15
    %t1 {mach_type: val} = Capply @camlExample__add_267, %t0, %y_302
    ret %t1
}
```

### camlExample__direct_274

Actual nested Cmm:

```text
Cop (Capply val,
  [Cconst_symbol ("camlExample__add_267", dbg);
   Cvar x/276;
   Cvar y/277],
  dbg)
```

SSA:

```text
define @camlExample__direct_274(%x_276 {mach_type: val}, %y_277 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: val} = Capply @camlExample__add_267, %x_276, %y_277
    ret %t0
}
```

### camlExample__nested_278

Actual nested Cmm:

```text
Cop (Capply val,
  [Cconst_symbol ("camlExample__square_271", dbg);
   Cop (Capply val,
     [Cconst_symbol ("camlExample__add_267", dbg);
      Cvar x/280;
      Cvar y/281],
     dbg)],
  dbg)
```

SSA:

```text
define @camlExample__nested_278(%x_280 {mach_type: val}, %y_281 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: val} = Capply @camlExample__add_267, %x_280, %y_281
    %t1 {mach_type: val} = Capply @camlExample__square_271, %t0
    ret %t1
}
```

### camlExample__operands_291

Actual nested Cmm:

```text
Cop (Capply val,
  [Cconst_symbol ("camlExample__add_267", dbg);
   Cop (Capply val,
     [Cconst_symbol ("camlExample__square_271", dbg);
      Cvar x/293],
     dbg);
   Cop (Capply val,
     [Cconst_symbol ("camlExample__square_271", dbg);
      Cvar y/294],
     dbg)],
  dbg)
```

SSA:

```text
define @camlExample__operands_291(%x_293 {mach_type: val}, %y_294 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: val} = Capply @camlExample__square_271, %y_294
    %t1 {mach_type: val} = Capply @camlExample__square_271, %x_293
    %t2 {mach_type: val} = Capply @camlExample__add_267, %t1, %t0
    ret %t2
}
```

### camlExample__square_271

Actual nested Cmm:

```text
Cop (Caddi,
  [Cop (Cmuli,
     [Cop (Caddi,
        [Cvar x/273; Cconst_int (-1, dbg)],
        dbg);
      Cop (Casr,
        [Cvar x/273; Cconst_int (1, dbg)],
        dbg)],
     dbg);
   Cconst_int (1, dbg)],
  dbg)
```

SSA:

```text
define @camlExample__square_271(%x_273 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Casr %x_273, 1
    %t1 {mach_type: int} = Caddi %x_273, -1
    %t2 {mach_type: int} = Cmuli %t1, %t0
    %t3 {mach_type: int} = Caddi %t2, 1
    ret %t3
}
```


## Update in Experiment 12

The discarded direct-call example is now supported: Capply typ_void emits an
ordered instruction with no result. Five additional Cmm/SSA checks cover the
former boundary; void calls in scalar-value positions are still rejected.
The earlier rejection description is historical.
