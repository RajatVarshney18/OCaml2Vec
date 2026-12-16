# Experiment 20 — Checked reads and writes on integer arrays

[Source](example.ml) · [Cases](cases/README.md) · [Cmm beside SSA](WALKTHROUGH.md) · [Results](dumps/validation/results.txt)

```ocaml
let compute x i =
  let a = [| x; x + 1; x + 2 |] in
  a.(i) <- a.(i) + 10;
  a.(i)
```

## How does an index reach a slot?

For `compute 5 1`, the three elements start as 5, 6, 7 and end as 5, 16, 7.
The returned word is 33, which decodes to 16. The pointer addresses slot zero.

| Byte offset | Initial word | Meaning |
|---|---|---|
| −8 | 3072 | three words, tag zero |
| 0 | 11 | tagged 5 |
| 8 | 13 | tagged 6 |
| 16 | 15 | tagged 7 |

1. `Calloc` initializes all three fields. The header load followed by
   `Clsr 9` gives 6, twice the length in this example.
2. `Ccheckbound bound, index` requires the unsigned tagged index to be below
   the bound. The valid tagged indices are 1, 3 and 5. A negative index
   becomes a large unsigned word. Failure raises `Invalid_argument`.
3. `Clsl` by 2 and two `Cadda` operations compute a byte displacement
   of `4 * (2*i + 1) - 4 = 8*i`. Preserve the intermediate address.
4. `Cload Word_int`, `Caddi` by 20 and `Cstore Word_int Assignment`
   implement the update. The final access reloads the updated value.

## Rules and open question

New opcodes are `Clsr`, `Cor` and `Ccheckbound`. The length case uses
`Cor` with 1 to restore the tag. Preserve all three checks in the main
program, even when they use identical operands. A check has no normal result.
With a [local handler](cases/06_catch/WALKTHROUGH.md) it terminates a block
with normal and exception successors. Constant indices can use a different
comparison, e.g. the unshifted header against 1023 for slot zero.

Half of the seeded trials cycle the second input through 0, 1 and 2.
The main test checks each slot independently even on failure. The test runtime
models the bounds exception as an opaque value and covers propagation and
a wildcard handler. Message inspection, pointer write barriers, float arrays
and runtime constructors such as Array.make are outside this experiment.
How can we distinguish arrays from records that share a tag-zero layout?

## Generated SSA for compute

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %i_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, 4
    %t1 {mach_type: int} = Caddi %x_269, 2
    %t2 {mach_type: val} = Calloc 3072, %x_269, %t1, %t0
    %t3 {mach_type: addr} = Cadda %t2, -8
    %t4 {mach_type: int} = Cload [chunk=Word_int, mutability=Mutable] %t3
    %t5 {mach_type: int} = Clsr %t4, 9
    Ccheckbound %t5, %i_270
    %t6 {mach_type: int} = Clsl %i_270, 2
    %t7 {mach_type: addr} = Cadda %t2, %t6
    %t8 {mach_type: addr} = Cadda %t7, -4
    %t9 {mach_type: int} = Cload [chunk=Word_int, mutability=Mutable] %t8
    %t10 {mach_type: int} = Caddi %t9, 20
    %t11 {mach_type: addr} = Cadda %t2, -8
    %t12 {mach_type: int} = Cload [chunk=Word_int, mutability=Mutable] %t11
    %t13 {mach_type: int} = Clsr %t12, 9
    Ccheckbound %t13, %i_270
    %t14 {mach_type: int} = Clsl %i_270, 2
    %t15 {mach_type: addr} = Cadda %t2, %t14
    %t16 {mach_type: addr} = Cadda %t15, -4
    Cstore [chunk=Word_int, mode=Assignment] %t16, %t10
    %t17 {mach_type: addr} = Cadda %t2, -8
    %t18 {mach_type: int} = Cload [chunk=Word_int, mutability=Mutable] %t17
    %t19 {mach_type: int} = Clsr %t18, 9
    Ccheckbound %t19, %i_270
    %t20 {mach_type: int} = Clsl %i_270, 2
    %t21 {mach_type: addr} = Cadda %t2, %t20
    %t22 {mach_type: addr} = Cadda %t21, -4
    %t23 {mach_type: int} = Cload [chunk=Word_int, mutability=Mutable] %t22
    ret %t23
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

All 9 programs passed 9,900 comparisons, 100 boundary pairs and
1,000 seeded trials per program. Native outcomes agree with both interpreters.
The tests also compare stock and extracted Cmm, operation paths, attributes,
literals, debug information, executed branches and heap contents between
the interpreters. The validator checks dominance and phi predecessors.
Run from the project root with the pinned compiler active.

```sh
dune build
sh experiments/20_arrays/generate_ir.sh
sh experiments/20_arrays/generate_cases.sh
dune runtest --force
```

See [compiler sources](../../docs/compiler_sources.md) and
[lowering rules](../../docs/lowering_rules.md). Semantic enrichment is deferred.
