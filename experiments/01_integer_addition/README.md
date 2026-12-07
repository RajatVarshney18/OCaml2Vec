# Experiment 01 — Simple Integer Addition

Completed and validated on 2026-12-02. The only source under investigation is:

```ocaml
let add x y = x + y
```

This report records the Experiment 01 milestone. Experiment 02 subsequently
generalized the shared arithmetic lowering and moved common dump commands to
`tools/generate_ir.sh`; this directory's wrapper remains the entry point.
The saved Cmm/SSA output and all Experiment 01 regression checks still pass.
See [Experiment 02](../02_nested_arithmetic/README.md) for the expanded opcode subset.
Experiment 03 adds immutable `Clet` support without changing this experiment's
SSA. Its original malformed-Clet rejection fixture reuses a parameter identity;
it now explicitly tests rejection of that duplicate binding identity.

Objective: translate the actual Cmm computational body of `add` into a minimal
single-block SSA while retaining the Cmm operations and tagged arithmetic.

## Environment and reproduction

The existing opam switch `4.14.2` supplies both `ocamlc` and `ocamlopt` version
4.14.2. Target: `x86_64-pc-linux-gnu`, architecture `amd64`, model `default`,
64-bit words, 63-bit OCaml integers, Flambda disabled. Dune is 3.24.2 and
`compiler-libs.optcomp` is installed. No compiler installation was changed.
Full configuration and verified flags are in [dumps/environment](dumps/environment).

From this directory:

```sh
./generate_ir.sh
```

Or from the project root:

```sh
dune build
./experiments/01_integer_addition/generate_ir.sh
dune runtest
```

The script fails on command errors or missing compiler flags. All tool
invocations use exact symbol `camlExample__add_267`, verified in this pinned
compilation. It deliberately fails if that symbol changes instead of guessing
from a source name. Dumps and native artifacts stay under `dumps/`.

## Actual artifacts

| Artifact | File |
|---|---|
| Inferred source signature | [typedtree/inferred_types.txt](dumps/typedtree/inferred_types.txt): `val add : int -> int -> int` |
| Parsed tree | [parsetree/example.txt](dumps/parsetree/example.txt) |
| Typedtree raw / readable | [raw](dumps/typedtree/raw/example.txt), [readable](dumps/typedtree/pretty/example.txt) |
| Raw / simplified Lambda | [raw](dumps/lambda/raw.txt), [simplified](dumps/lambda/simplified.txt) |
| Clambda | [clambda/example.txt](dumps/clambda/example.txt) |
| Stock compiler Cmm | [cmm/raw/example.txt](dumps/cmm/raw/example.txt) |
| Structured extraction rendered by `Printcmm` | [cmm/raw/extracted.txt](dumps/cmm/raw/extracted.txt), byte-identical to stock |
| Readable Cmm constructor tree | [cmm/pretty/example.txt](dumps/cmm/pretty/example.txt) |
| Compact nested Cmm expression | [cmm/pretty/example_expression.txt](dumps/cmm/pretty/example_expression.txt) |
| Linear IR | [linear/example.txt](dumps/linear/example.txt) |
| Assembly | [assembly/example.s](dumps/assembly/example.s) |
| Native binary artifacts / Typedtree | `dumps/compiled/example.{cmi,cmx,o,cmt}` |
| Actual SSA | [ssa/example.ssa](dumps/ssa/example.ssa) |
| Validation output | [validation/results.txt](dumps/validation/results.txt) |

This experiment uses native compilation; no `.cmo` is needed. The raw textual
Typedtree and binary `.cmt` are preserved independently of the readable report.
The latter displays source types only for inspection, without enriching SSA.

## Cmm and translation

The actual compiler function is:

```text
(function{example.ml:1,8-19} camlExample__add_267 (x/269: val y/270: val)
 (+ (+ x/269 y/270) -1))
```

The `+` printed by `Printcmm` is the constructor `Caddi`, as verified directly
in the structured tree. The body is:

```text
Cop (Caddi,
  [Cop (Caddi, [Cvar x/269; Cvar y/270], dbg);
   Cconst_int (-1, dbg)], dbg)
```

Here `x/269` and `y/270` denote compiler variable identities, and `dbg` abbreviates
the preserved debug information. The actual generated SSA is:

```text
define @camlExample__add_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    ret %t1
}
```

The later amd64 assembly combines this arithmetic into
`leaq -1(%rax,%rbx), %rax` followed by `ret`. Our SSA retains the two original
Cmm operations rather than adopting that target-specific instruction selection.

`val` and `int` here are Cmm machine types. The return is printed as machine
`int`, rather than the illustrative specification's `val`, because the pinned
compiler's `Selectgen.oper_result_type` returns `typ_int` for `Caddi`.
`Cmm.fundecl` itself has no declared return machine type. This does not change
the runtime tagging or infer a source semantic type.

Constants emit no instructions; variables resolve by original identity;
operations lower operands right-to-left and emit a fresh result; the body
result becomes `ret`. No `Clet`, control flow, calls, load/store, allocation,
or other operation has been implemented. Full decisions and pinned definitions
are in [architecture](../../docs/architecture.md),
[rules](../../docs/lowering_rules.md) and
[source audit](../../docs/compiler_sources.md).

For source values 5 and 10, tagged inputs are 11 and 21. `%t0` holds 32;
`%t1` holds 31, representing source result 15. The subtraction of the redundant
tag is preserved as **`Caddi` with literal `-1`**, exactly as in Cmm. The inner
temporary is not a tagged source integer.

## Validation results

`dune build`, the generation script and `dune runtest` all passed.

- The entire extracted Cmm rendering equals the stock compiler dump, including
  data and initialization. `-dcmm-invariants` also passes in stock compilation.
- SSA output and extracted Cmm are identical across two separate processes.
- Structural checks verify two `Caddi` instructions, exact parameter identities,
  `-1`, def/use ordering, machine types, return and tree-path traceability.
- Fifteen negative checks exercise unsupported expressions/opcodes, unbound
  variables, malformed arity, duplicate definitions/parameters, use-before-def,
  unknown returns/parameters and wrong result/return types. Same-name distinct
  compiler variables are also verified to remain distinct.
- **1,100 input pairs** agree between independent Cmm and SSA evaluation and a
  separate native harness: all 100 ordered pairs of ten chosen values
  (including zero, negatives, min/max and adjacent boundaries), plus 1,000
  deterministic random pairs spanning the source integer range.

Observed overflow results:

| Native source computation | Native result | Cmm and SSA tagged machine word |
|---|---:|---:|
| `5 + 10` | 15 | 31 |
| `max_int + 1` | -4611686018427387904 | -9223372036854775807 |
| `min_int + (-1)` | 4611686018427387903 | 9223372036854775807 |

Machine arithmetic is evaluated modulo 2^64 with `Int64`, not the host OCaml
63-bit `int`. The tagging algebra is documented in the lowering rules.

## Omissions and open questions

The compiler emits five `Cdata` phrases (two empty), including the static
closure `camlExample__1`, its `caml_curry2` entry and direct `add` pointer,
the module block `camlExample`, and the GC roots table. It also emits
`camlExample__entry`, which installs the closure into the module block and
returns tagged unit `1`. These remain visible in raw/readable Cmm but are
omitted from SSA. The result is equivalence of the selected arithmetic body
on tagged integer inputs, not whole-module or executable LLVM equivalence.

The Typedtree confirms a source `int -> int -> int` function. This is a possible
future semantic correspondence, not an annotation inferred from Cmm types or
names. Semantic provenance mapping, type enrichment, embeddings, general CFGs,
other targets/compiler configurations and subsequent experiments are deferred.

No blockers remain for Experiment 01. The only next decision is researcher
approval before beginning Experiment 02.
