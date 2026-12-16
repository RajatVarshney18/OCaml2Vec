# Experiment 19 — Abstract types behind a module signature

[Source](example.ml) · [Cases](cases/README.md) · [Cmm beside SSA](WALKTHROUGH.md) · [Results](dumps/validation/results.txt)

```ocaml
module Box : sig
  type t
  val make : int -> t
  val read : t -> int
end = struct
  type t = int
  let[@inline never] make x = x
  let[@inline never] read x = x
end

let compute x y = Box.read (Box.make x) + y
```

## What survives abstraction?

The client knows that `Box.make` produces a `Box.t` and `Box.read` consumes one.
Only the implementation knows that `t = int`. The [negative test](boundaries/invalid_client.txt)
appends `let invalid = Box.read 42` and confirms that type checking rejects it.
The two inline attributes keep the calls visible for comparison.

Both functions simply return their arguments in this build. For `compute 4 3`,
the tagged word 9 passes through both calls. Adding 7 and subtracting 1
gives 15, the representation of 7. No wrapper allocation is necessary.

| Hidden representation | make | read |
|---|---|---|
| int | return argument | return argument |
| [record](cases/01_record/WALKTHROUGH.md) | Calloc 1024, x | Cload at offset 0 |
| [pair](cases/02_pair/WALKTHROUGH.md) | Calloc 2048, 1, x | Cadda by 8 then Cload |

## Rules and open question

The Typedtree inspector visits `Tstr_module`, `Tmod_constraint` and
`Tmod_structure` and prints the exposed signature. Cmm already expresses
the implementation with ordinary functions, blocks and memory accesses.
No new SSA opcode is needed. The scope is same-unit sealed structures and
their function bodies. General module initialization, functors and separate
compilation remain open. How should a future analysis distinguish public
`Box.t` from its private representation when both have machine type `val`?

## Generated SSA for compute

```text
define @camlExample__compute_278(%x_280 {mach_type: val}, %y_281 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: val} = Capply @camlExample__make_268, %x_280
    %t1 {mach_type: val} = Capply @camlExample__read_271, %t0
    %t2 {mach_type: int} = Caddi %t1, %y_281
    %t3 {mach_type: int} = Caddi %t2, -1
    ret %t3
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

All 7 programs passed 7,700 comparisons, 100 boundary pairs and
1,000 seeded trials per program. Native outcomes agree with both interpreters.
The tests also compare stock and extracted Cmm, operation paths, attributes,
literals, debug information, executed branches and heap contents between
the interpreters. The validator checks dominance and phi predecessors.
Run from the project root with the pinned compiler active.

```sh
dune build
sh experiments/19_abstract_types/generate_ir.sh
sh experiments/19_abstract_types/generate_cases.sh
dune runtest --force
```

See [compiler sources](../../docs/compiler_sources.md) and
[lowering rules](../../docs/lowering_rules.md). Semantic enrichment is deferred.
