# Experiment 21 — Loop-carried values in while and for loops

[Source](example.ml) · [Cases](cases/README.md) · [Cmm beside SSA](WALKTHROUGH.md) · [Results](dumps/validation/results.txt)

```ocaml
let compute x y =
  let total = ref x in
  let i = ref 0 in
  while !i < (y land 7) do
    total := !total + !i;
    incr i
  done;
  !total
```

## How does a value reach the next iteration?

The low three bits of y bound the experiment to zero through seven iterations.
For `compute 5 3` the header sees the following decoded values.

| total | i | action |
|---|---|---|
| 5 | 0 | add 0 |
| 5 | 1 | add 1 |
| 6 | 2 | add 2 |
| 8 | 3 | return 8 |

The raw Cmm binds two mutable locals. The inner recursive `Ccatch` receives
`Cexit 2` on entry and after each iteration. The outer handler receives
`Cexit 1` when the test fails. These numbers are compiler-local labels.
The test uses `Cand` with 15 because the limit is tagged. Incrementing
the tagged counter adds 2.

## Rules and open question

Reserve header phi results before lowering the body. Attach the initial
values from entry and the updated values from every back edge after lowering.
In b2, %t0 is total and %t1 is i. The two phis read their inputs together.
For zero iterations the initial total reaches the return unchanged. For
`for` and `downto`, preserve the compiler's inclusive end test on the old
counter. This also handles the [max_int case](cases/10_extreme/WALKTHROUGH.md).

No computational opcode is added. The new control shape is a single
parameterless recursive handler in effect position entered by a matching
static exit. General mutually recursive handlers remain unsupported.
A phi is reserved for every in-scope mutable local, including unchanged ones.
If an integer phi receives a val input, propagate val through dependent
phis and the return until stable. See [widening](cases/09_widen/WALKTHROUGH.md).
Interpreter step limits guard the tests only. How should future source types
follow a mutable binding across its different SSA definitions?

## Generated SSA for compute

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: val} {
entry:
    br b2
b1:
    br b6
b2:
    %t0 {mach_type: val} = phi [entry: %x_269], [b5: %t5]
    %t1 {mach_type: int} = phi [entry: 1], [b5: %t6]
    %t2 {mach_type: int} = Cand %y_270, 15
    %t3 {mach_type: int} = Ccmpi [predicate=Clt] %t1, %t2
    condbr %t3, b3, b4
b3:
    %t4 {mach_type: int} = Caddi %t0, %t1
    %t5 {mach_type: int} = Caddi %t4, -1
    %t6 {mach_type: int} = Caddi %t1, 2
    br b5
b4:
    br b1
b5:
    br b2
b6:
    ret %t0
}
```

## Evidence and reproduction

The [compiler configuration](dumps/environment/config.txt) records OCaml 4.14.2,
amd64, Flambda disabled. Follow the [inferred interface](dumps/typedtree/inferred.txt),
[Typedtree](dumps/typedtree/example.txt), [raw Cmm](dumps/cmm/raw/example.txt),
[constructor tree](dumps/cmm/pretty/example_expression.txt) and [SSA](dumps/ssa/example.ssa).
The [dump directory](dumps/) also contains the parse tree, Lambda, Clambda,
linear code and assembly. The compiler-libs extractor reads actual Cmm values.
The pretty text is only a view.

All 11 programs passed 12,100 comparisons, 100 boundary pairs and
1,000 seeded trials per program. Native outcomes agree with both interpreters.
The tests also compare stock and extracted Cmm, operation paths, attributes,
literals, debug information, executed branches and heap contents between
the interpreters. The validator checks dominance and phi predecessors.
Run from the project root with the pinned compiler active.

```sh
dune build
sh experiments/21_loops/generate_ir.sh
sh experiments/21_loops/generate_cases.sh
dune runtest --force
```

See [compiler sources](../../docs/compiler_sources.md) and
[lowering rules](../../docs/lowering_rules.md). Semantic enrichment is deferred.
