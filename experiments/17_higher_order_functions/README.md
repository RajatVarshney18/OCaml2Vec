# Experiment 17 — Higher-order functions

```ocaml
let[@inline never] apply_twice f x = f (f x)
let increment x = x + 1

let compute x y = apply_twice increment x + y
```

Compare the [source](example.ml), [inferred signature](dumps/typedtree/inferred.txt),
[pretty Typedtree](dumps/typedtree/pretty/example.txt), [stock Cmm](dumps/cmm/raw/example.txt)
and [walkthrough with nested Cmm and SSA](WALKTHROUGH.md).
The attributes keep selected calls visible in these compiler builds.

## Follow a callback

For compute 3 10, increment first returns 4 and then 5. Adding 10 gives 15.
Compute loads the increment closure from the module table and passes it to
apply_twice. The callback is an ordinary Val parameter in Cmm. Read the
[nested application](dumps/cmm/pretty/camlExample__apply_twice_267.txt) alongside
the actual [function SSA](dumps/ssa/camlExample__apply_twice_267.ssa).

```text
%t0 {mach_type: val} = Cload [chunk=Word_val, mutability=Mutable] %f_269
%t1 {mach_type: val} = Capply %t0, %x_270, %f_269
%t2 {mach_type: val} = Cload [chunk=Word_val, mutability=Mutable] %f_269
%t3 {mach_type: val} = Capply %t2, %t1, %f_269
ret %t3
```

The inner application runs first. Each load reads the code address in field 0.
Both calls pass the closure as their last operand so the callee can access its
environment. The outer call consumes %t1. Both loads remain in SSA because both
occur in Cmm. The original Capply result and Word_val load supply machine Val.

## Generalization

The translator already handles function values through parameters, return values,
branch joins, captures, and tuple, record and list fields. A callback can also
raise or update shared memory. The existing exception edges and ordered effects
apply. Recursive map and filter use ordinary direct recursion with an indirect
callback. The binary fold callback goes through the compiler's caml_apply2.
See [all 15 cases](cases/README.md). These are local implementations of list
functions, so the experiment does not depend on external library bodies.

The new closed-group check accepts supplied static declarations, resolves their
entry symbols and checks their parameter counts even when no dynamic Calloc
mentions the code. The negative test supplies a missing static callback.
The runtime checks actual code/environment agreement. The tests separately
count indirect calls for every input, including zero on the empty map branch,
three for composition (the composed function and two callbacks), and two for
apply_twice. The main run exercised 2,200 indirect calls.

## Reproduction and validation

Run from the repository root with OCaml 4.14.2, non-Flambda, amd64 Linux,
64-bit words and 63-bit integers.

```sh
dune build
dune runtest
sh experiments/17_higher_order_functions/generate_ir.sh
sh experiments/17_higher_order_functions/generate_cases.sh
```

All [suite results](dumps/validation/suite.txt) passed, covering 17,600
native/Cmm/SSA comparisons. Each source uses 100 boundary pairs and 1,000
deterministic random pairs. The native harness observes integer outcomes.
Cmm and SSA additionally compare executed operation paths, branch choices,
allocation counts and heap words using separate heaps and a shared test
runtime. Generated helper bodies are recorded separately from the stock
compilation unit. Each SSA file is reproduced by the CLI.

These tests cover selected functions with initialized module slots and
successful allocations. They do not prove every possible indirect target,
model garbage collection or translate whole external libraries. Semantic
enrichment and embeddings remain deferred.
