# Experiment 16 — currying and partial application

The [main example](example.ml) supplies one argument now and the other later.

```ocaml
let[@inline never] add x y = x + y
let[@inline never] apply f x = f x
let compute x y =
  let add_x = add x in
  apply add_x y
```

For `compute 5 10`, creating `add_x` saves 5. Calling it with 10 returns 15.
The attributes keep the call boundaries visible. OCaml may specialize other
programs differently. See the [pretty Cmm](dumps/cmm/pretty/example_expression.txt),
[entry SSA](dumps/ssa/example.ssa) and [complete walkthrough](WALKTHROUGH.md).

## Follow the saved argument

The compiler emits a unary wrapper. This is the body of compute in the actual SSA.

```text
%t0 {mach_type: val} = Cload [chunk=Word_val, mutability=Mutable] &camlExample
%t1 {mach_type: val} = Calloc 4343, @camlExample__fun_289, 72057594037927941, %x_277, %t0
%t2 {mach_type: val} = Capply @camlExample__apply_271, %t1, %y_278
ret %t2
```

The first load reads the original function closure from its module slot.
The header 4343 encodes four fields and tag 247. The fields hold wrapper code,
unary info, x and the original closure. The wrapper loads x at byte offset 16
and calls add directly with x and the new argument. We retain the original
closure field even though this particular wrapper skips reading it.

## When the function is unknown

Compare [case 03](cases/03_unknown/WALKTHROUGH.md), where the generic apply
function receives add as a value. Its first call enters caml_curry2. That
helper allocates a closure containing the supplied argument and previous
closure. The next call enters caml_curry2_1, retrieves both, and calls the
original direct entry. See the [executed functions](cases/03_unknown/dumps/validation/results.txt).
The list of generated helpers can be longer than the list actually executed.

| Field | Unary closure | Two or more arguments in the tested layouts |
|---|---|---|
| 0 | Unary code | Curry entry for one argument |
| 1 | Arity 1, environment begins at 2 | Remaining arity, environment begins at 3 |
| 2 | First capture if present | Direct entry for all remaining arguments |
| 3 onward | Further captures | Captures if present |

A header alone cannot distinguish these shapes. [Case 12](cases/12_captured_binary/WALKTHROUGH.md)
also has header 4343, but its fields are caml_curry2, info 144115188075855879,
the direct function address and one capture. The captured value starts at byte
24. The info word uses its top eight bits for arity and encodes the environment
start in words above the low tag bit.

For [case 05](cases/05_shortcut/dumps/ssa/caml_apply2.ssa), caml_apply2 loads
the info word, shifts right by 56 with Casr and compares the result with 2.
A match calls field 2 with both arguments and the closure. Otherwise it calls
field 0 twice, using the first result as the second closure. The original
Cifthenelse becomes condbr and a result phi. [Case 06](cases/06_fallback/WALKTHROUGH.md)
exercises that fallback. [Case 14](cases/14_underapply_two/WALKTHROUGH.md)
shows the fallback returning a function when one argument remains.

## Implementation and evidence

The shared extractor uses the current compilation unit's requests and OCaml
4.14.2 compiler-libs Cmm_helpers.generic_functions. The [unit dump](dumps/cmm/raw/example.txt)
is checked against stock ocamlopt -dcmm. The [helper dump](dumps/cmm/raw/helpers.txt)
is generated separately using the compiler's linker helper generator. We lower
those structured bodies with the same translator. The CLI and pretty printer
can select a helper by its exact symbol. The [static data](dumps/ssa/static_closures.txt)
preserves both code addresses where applicable.

Calloc checks code positions, header size, tag, info and environment offset.
Capply now accepts an indirect callee with one or more arguments followed by
the environment. Original result metadata, operand ordering and exceptional
edges remain intact. Clet, memory loads, shifts, comparisons and joins reuse
existing rules. No source function type is inferred from machine Val.

## Reproduce and inspect

Use the pinned OCaml 4.14.2 non-Flambda amd64 Linux switch with 64-bit words.
Run these commands from the repository root.

```sh
dune build
dune runtest
sh experiments/16_partial_application/generate_ir.sh
sh experiments/16_partial_application/generate_cases.sh
sh experiments/15_closures/generate_boundaries.sh
```

The [14 additional cases](cases/README.md) and main example passed 16,500
native/Cmm/SSA comparisons, including boundary integers and deterministic
random pairs. Checks cover executed operation and branch traces, exact symbol
and literal preservation, heap contents, expected allocation counts, helper
execution, dominance and phi inputs. Each function is regenerated with the CLI
and compared to its saved SSA. All 392 earlier saved function SSA files,
including aliases, reproduced byte for byte. The prior binary closure boundary
is now case 12. Mutual recursion with infix headers still rejects explicitly.

## Limits

The test runtime initializes known static function slots from module-entry
stores and models code pointers with deterministic handles. It checks which
entry and environment are used on each executed call. The two evaluators share
this memory model. Native execution independently checks the returned result.
Candidate symbols alone cannot prove which target every indirect call reaches.
Module startup, arbitrary static objects, GC, tupled calling conventions and
mutually recursive closure groups remain outside this experiment. Tests focus
on ordinary curried functions of two and three arguments. Generated helpers may
include additional arities for the test harness functions. General behavior at
large arities and across external modules remains open. Semantic types and
embeddings are deferred.
