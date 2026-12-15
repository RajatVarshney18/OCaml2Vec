# Experiment 18 — Polymorphism

```ocaml
let[@inline never] id x = x

let compute x y =
  let a = id x in
  let p = id (x, y) in
  a - snd p
```

Compare the [source](example.ml), [inferred signature](dumps/typedtree/inferred.txt),
[pretty Typedtree](dumps/typedtree/pretty/example.txt), [stock Cmm](dumps/cmm/raw/example.txt)
and [walkthrough with nested Cmm and SSA](WALKTHROUGH.md).
The attributes keep selected calls visible in these compiler builds.

## Follow one body at two source types

The compiler infers id : 'a -> 'a. For compute 5 10, the first call returns
the tagged word 11. The second returns the original pointer to (5,10).
Reading the second field yields 10 and subtraction gives -5. See the
[actual caller](dumps/ssa/example.ssa) and [nested Cmm](dumps/cmm/pretty/example_expression.txt).

```text
%t0 {mach_type: val} = Capply @camlExample__id_267, %x_272
%t1 {mach_type: val} = Calloc 2048, %x_272, %y_273
%t2 {mach_type: val} = Capply @camlExample__id_267, %t1
```

Both calls target [the same function](dumps/ssa/camlExample__id_267.ssa).
Its Cmm body is a single Cvar, which lowers to ret of the parameter. The
caller subsequently uses Cadda at byte offset 8 and Cload to access the pair.
The test verifies the identity of the returned word on each call, including
the original pair address and both stored fields. A newly allocated equal pair
would fail this check.

The [14 cases](cases/README.md) include local generalization, independent type
variables, parameterized records and variants, options, lists, trees, references,
functions and an explicitly polymorphic record field. In case 08 the same map
body transforms integers into pairs and then pairs back into integers. Case 13
invokes one record field at two different types.

## Rules and limits

Keep the actual Cmm operations and machine types for each occurrence. No new
opcode, type argument, specialization or runtime type test is introduced by
our translator. The compiler can still optimize individual examples differently.
The source signature and Typedtree remain separate inspection artifacts.
A future question is how to retain both the general binding and each use's
instantiation when multiple uses share a single body. No mapping is implemented.

Two [boundaries](boundaries/README.md) distinguish a compiler type error from
an unsupported runtime operation. Cases 01, 02, 10 and 12 constrain the compared
input to int to keep comparison in the existing subset. Their generic functions
remain polymorphic. General structural comparison via Cextcall remains unsupported.

## Reproduction and validation

Run from the repository root with OCaml 4.14.2, non-Flambda, amd64 Linux,
64-bit words and 63-bit integers.

```sh
dune build
dune runtest
sh experiments/18_polymorphism/generate_ir.sh
sh experiments/18_polymorphism/generate_cases.sh
sh experiments/18_polymorphism/generate_boundaries.sh
```

All [suite results](dumps/validation/suite.txt) passed, covering 16,500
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
