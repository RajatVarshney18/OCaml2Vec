# OCaml2Vec — Incremental Cmm-to-Typed-SSA Research Project

## 1. Objective

Develop an OCaml-native, LLVM-like SSA representation (its not LLVM IR but a custom SSA representaion for Functional Programs enriched with rich sematic types wherever possible) for functional program embeddings, inspired by **IR2Vec: LLVM IR Based Scalable Program Embeddings**. The research hypothesis is that behaviorally equivalent programs should have similar embeddings (close to each other in the embedding space); this must eventually be evaluated experimentally, not assumed.

Develop the project incrementally, using one minimal OCaml example at a time. Prioritize understanding, correctness, reproducibility and traceability over implementation speed.

## 2. Environment and authoritative references

- Pin upstream **OCaml 4.14.2**. The researcher already has a compiler setup.
- Reference: https://github.com/ocaml/ocaml/tree/4.14.2
- Inspect `ocamlopt -version`, `ocamlopt -config`, target architecture, word size, Flambda setting and available compiler-libs interfaces.
- Inspect the existing workspace before editing. If a previous Cmm-to-TAC implementation exists (including code targeting OCaml 5.x), assess reuse and compatibility before refactoring. Do not overwrite working code unnecessarily.
For an earlier implementation of cmm to tac conversion, you can refrence the code from this url - "https://github.com/hghit-harshit/ocaml2vec"
- Verify all constructor names, signatures, evaluation-order rules and compiler APIs against the pinned source. Do not invent APIs.

## 3. Architecture and phases

```text
OCaml source
  |                     |
Typedtree (.cmt)        Cmm (structured)
  |                     |
Type extraction         Structural lowering
  |                     |
Provenance mapping      LLVM-like SSA
  |                     |
  +------> Semantically typed SSA
                    |
             Vocabulary extraction
                    |
             Program embeddings
```

1. **Phase I:** Faithful structural Cmm-to-SSA lowering.
2. **Phase II:** Extract semantic types from Typedtree and project them onto SSA using evidence-based provenance.
3. **Phase III:** Build a compact seed vocabulary and investigate symbolic and flow-aware embeddings inspired by IR2Vec.

The initial output is a custom research IR, not necessarily executable LLVM IR. Do not implement Phase II or III prematurely.

## 4. Mandatory IR design principles

### 4.1 Cmm-native computational opcodes

Retain original Cmm operation constructor names and capitalization as SSA opcodes. For example, `Caddi`, `Csubi`, `Cmuli`, `Cload`, `Cstore`, `Calloc`, `Capply`. These are candidate examples; verify exact availability and payloads in 4.14.2. Do not rename them to LLVM `add`, `sub`, `mul`, etc.

Preserve operation attributes such as comparison predicates, memory chunks, mutability, allocation information and call signatures wherever applicable. Keep attributes separate from the base opcode vocabulary rather than creating a token for every attribute combination.

Distinguish Cmm expression constructors from operation constructors:

| Cmm construct | SSA treatment |
|---|---|
| `Cvar` | Operand lookup using original variable identity |
| `Cconst_int` | Constant operand, preserving machine value |
| `Clet` | Lower binding and extend lexical environment |
| `Cop` | Lower underlying operation and operands |
| `Caddi` | Computational SSA opcode |

Introduce a separate minimal structural vocabulary (`ret`, `br`, `condbr`, `phi`, `switch`, `unreachable` etc) only when needed during SSA conversion. Not every expression constructor should become an opcode.

### 4.2 Faithfulness before normalization

Preserve Cmm arithmetic, tagging, memory accesses, allocation, evaluation order, effects and control flow. Do not silently simplify tagged arithmetic into source-level arithmetic. Any future normalization must be a separate pass with its own tests.

### 4.3 Separate type layers

Distinguish:
- Cmm machine types (including multi-component types where relevant).
- Runtime representation (tagged integer, pointer, raw intermediate, etc.).
- Source-level semantic types (int, bool, polymorphic types, etc.).
- Provenance linking source bindings/expressions to lowered values.

Do not infer source types solely from machine types or variable names. Unknown and ambiguous annotations are legitimate. Not every machine temporary corresponds to a source expression.

## 5. Input extraction

Prefer structured `Cmm.expression` and function/phrase representations over parsing `-dcmm` text. Investigate compiler-libs, compiler pipeline integration and, if needed, a minimal extraction hook in pinned compiler sources. Choose the simplest verified mechanism. Keep extraction independent from lowering.

Text dumps are for inspection and regression fixtures, not a guaranteed stable serialization format. If structured extraction is blocked, report the blocker and alternatives before introducing a temporary parser. Preserve `.cmt` artifacts for future Typedtree extraction.

## 6. Suggested project structure

Adapt to the existing repository; create only files required by the current milestone.

```text
ocaml2vec/
  README.md
  dune-project
  lib/
    ssa.ml
    ssa.mli
    ssa_builder.ml
    ssa_printer.ml
    ssa_validate.ml
    cmm_to_ssa.ml
    cmm_extract.ml
  bin/
    main.ml
  experiments/
    01_integer_addition/
      example.ml
      generate_ir.sh
      dumps/
        cmm/
          raw/
            example_raw_cmm.txt
          pretty/
            example_pretty_cmm.txt
        typedtree/
          raw/
            example_raw_typedtree.txt
          pretty/
            example_pretty_typedtree.txt
        compiled/
          example.cmt
          example.cmo
          example.cmi...
        tac/
          example_tac.txt
      README.md  
  tests/
    test_integer_addition.ml
  docs/
    architecture.md
    lowering_rules.md
    opcode_vocabulary.md
    type_system.md
    progress.md
```

Add appropriate Dune files if using Dune. Use OCaml algebraic data types for the IR, not arbitrary instruction strings. Keep extraction, IR, builder, lowering, printer and validation logically separate without unnecessary abstractions. Use deterministic temporary identifiers and original Cmm variable identities, not textual names alone.

## 7. Incremental roadmap

| Experiment | Feature | New concepts |
|---|---|---|
| 01 | Integer addition | Constants, variables, operations, return |
| 02 | Nested arithmetic | Recursive flattening |
| 03 | Local let bindings | Lexical translation environment |
| 04 | Conditionals | Blocks, branches, phi nodes |
| 05 | Direct calls | Arguments, results, symbols |
| 06 | Booleans | Comparisons, short circuiting |
| 07 | Tuples | Allocation and field access |
| 08 | Records | Structured memory access |
| 09 | Algebraic data types | Constructor tags and payloads |
| 10 | Pattern matching | Switches and decision trees |
| 11 | Recursion | Recursive calls and tail calls |
| 12 | Lists | Recursive heap structures |
| 13 | Mutable references | Effects, loads and stores |
| 14 | Closures | Code pointers and environments |
| 15 | Partial application | Currying and indirect calls |
| 16 | Higher-order functions | Function values and dynamic application |
| 17 | Polymorphism | Type variables and instantiation |
| 18 | Abstract data types and modules | Type abstraction and module representation |

The roadmap is provisional. Actual compiler output may reveal dependencies. Do not implement later experiments until the researcher approves the next milestone.

## 8. Experiment 01 — the only initial implementation task

Create `experiments/01_integer_addition/example.ml`:

```ocaml
let add x y = x + y
```

Avoid I/O, explicit calls, conditionals and other source-level features. The compiler may still emit static closures, module initialization and data phrases. Identify these, but initially lower only the computational body of `add`. Clearly report omitted components; do not claim whole-module equivalence.

### 8.1 Generate actual compiler artifacts

Run from the experiment directory using a reproducible shell script. Verify flags against the installed compiler, fail clearly on errors, and keep dumps separate.

```bash
set -eu
mkdir -p dumps
ocamlopt -version > dumps/00_version.txt
ocamlopt -config > dumps/00_config.txt
ocamlc -i example.ml > dumps/01_types.txt
ocamlopt -dparsetree -c example.ml 2> dumps/02_parsetree.txt
ocamlopt -dtypedtree -c example.ml 2> dumps/03_typedtree.txt
ocamlopt -drawlambda -c example.ml 2> dumps/04_rawlambda.txt
ocamlopt -dlambda -c example.ml 2> dumps/05_lambda.txt
ocamlopt -dclambda -c example.ml 2> dumps/06_clambda.txt
ocamlopt -dcmm -c example.ml 2> dumps/07_cmm.txt
ocamlopt -dlinear -c example.ml 2> dumps/08_linear.txt
ocamlopt -bin-annot -S -c example.ml
cp example.s dumps/09_assembly.s
cp example.cmt dumps/10_typedtree.cmt
```
Use the appropriate directory strcuture for the compiler dumps. Also create a seperate tools directory where you you write the specific tools to print the cmm and typedtree representation in a more human readable format which is easy to understand and decodable by humans.

Inspect the actual Cmm function symbol, parameters, machine types, expression tree, operations and compiler-generated data. Document the corresponding pinned compiler source files and definitions.

### 8.2 Illustrative target SSA

OCaml integers use `T(n) = 2n + 1`. Tagged addition satisfies `T(x+y) = T(x)+T(y)-1` under target-width modular arithmetic.

If the actual Cmm expression is `(+ (+ x y) -1)`, an illustrative SSA output is:

```text
define @add(%x: val, %y: val) -> val {
entry:
    %t0 = Caddi %x, %y
    %t1 = Caddi %t0, -1
    ret %t1
}
```

This is NOT a verified dump or mandatory golden output. Preserve the actual compiler tree, operation order, symbol identities and machine types. If the compiler produces a different expression, lower that expression faithfully. Use the original Cmm operation names.

### 8.3 Minimal lowering rules

- Constants return constant operands without emitting instructions.
- Variables return operands from the translation environment.
- Operations recursively lower operands in the required evaluation order, emit a fresh SSA definition using the original operation constructor, and return that value.
- Functions register parameters, create an entry block, lower the body and emit a return terminator for this supported subset.
- Unsupported constructors must produce explicit diagnostics, not silently disappear.

```text
lower(expr, env, builder):
  match expr:
    Constant(c): return constant_operand(c)
    Variable(v): return env.lookup(v.identity)
    Operation(op, args):
      operands = lower_in_required_evaluation_order(args)
      result = builder.fresh_value()
      builder.emit(result, op, operands, attributes)
      return result
    Otherwise: report_unsupported(expr)
```

For pure straight-line arithmetic, recursive flattening is sufficient. Do not implement dominance frontiers or general SSA reconstruction yet. Preserve machine-width arithmetic and avoid introducing unsupported assumptions about evaluation order for later effectful expressions.

### 8.4 Validation and acceptance criteria

- Each SSA temporary has exactly one definition; operands are defined before use in the entry block.
- Parameters, constants, opcode attributes and terminators are correct.
- Output is deterministic and traceable to actual Cmm.
- Unsupported constructs fail explicitly.
- Validate arithmetic with tagged inputs, including zero, negatives and target-width boundary cases. Example: source 5 and 10 -> machine 11 and 21 -> machine 31 -> source 15.
- Compare SSA evaluation with native OCaml results where practical using a separate test harness. Respect machine-width wraparound.
- Build and run tests; report actual outcomes, not predicted successes.
- Save actual generated SSA and document all omissions.

## 9. Future semantic enrichment (Phase II)

Extract structured Typedtree from `.cmt` using verified compiler-libs APIs. Investigate binding identities, source locations, debug information and provenance through compiler transformations. Names and locations alone may be insufficient; mappings may be one-to-many, many-to-one or unavailable.

Example of intended annotation syntax (not actual LLVM IR):

```text
define @add(%x: val {semantic_type: int},
            %y: val {semantic_type: int}) -> val {semantic_type: int} {
entry:
    %t0 = Caddi %x, %y
    %t1 = Caddi %t0, -1 {semantic_type: int}
    ret %t1
}
```

Here `%t0` is a raw intermediate, not a correctly tagged source integer. Do not assign it `int` merely because it participates in integer arithmetic. Preserve the distinction between source types and runtime encodings.

Eventually support primitive, product, sum, function, polymorphic, recursive and abstract types. Preserve unknown/ambiguous/compiler-generated classifications. Keep enrichment separate from structural lowering; do not change computational behavior when annotating.

## 10. Future seed vocabulary (Phase III)

Maintain separate vocabulary categories:

- Computational opcodes: exact supported Cmm operation names (`Caddi`, etc.).
- Structural opcodes: `ret`, `phi`, `br`, etc., as introduced.
- Machine types: grounded in Cmm definitions.
- Semantic types: extracted from Typedtree, with a later strategy for parameterized and user-defined types.
- Operand categories: variable, constant, parameter, global symbol, function symbol (provisional) (may be abstracted by default symbols).

Do not treat arbitrary temporary names, raw symbols or every literal as independent seed tokens. Preserve exact information in the IR and normalize only in the embedding pipeline. Keep parameterized operation attributes available without multiplying base opcode tokens unnecessarily.

Maintain `docs/opcode_vocabulary.md` with each supported opcode, original constructor, category, operands, attributes, machine-type constraints, lowering rule, semantics and first supporting experiment. Initially register only actually supported operations. A compact vocabulary is a research design choice, not proof of behavioral equivalence.

## 11. Per-experiment workflow and documentation

For each experiment: choose minimal source -> generate actual IRs -> inspect Cmm constructors -> extend lowering rules -> generate SSA -> validate -> update vocabulary and documentation -> researcher review.

Each experiment README must record objective, source, compiler configuration, actual IRs, Cmm explanation, new constructors, lowering rules, SSA output, test results, vocabulary additions, limitations, potential semantic correspondences and open questions.

Maintain central architecture, lowering rules, vocabulary and progress documentation. Keep code and docs synchronized. Explain newly introduced abstractions and avoid unrelated refactoring.

## 12. First Codex session — explicit stopping point

1. Inspect workspace and existing implementation, if any.
2. Verify OCaml 4.14.2 and compiler configuration.
3. Inspect pinned Cmm definitions and choose a verified structured extraction mechanism.
4. Create Experiment 01 and generate all relevant IRs.
5. Explain actual Cmm and propose minimal SSA types.
6. Implement only the required lowering rules and printer/validation.
7. Generate and test SSA using Cmm-native opcodes.
8. Document the initial vocabulary and limitations.

If blocked by inaccessible compiler APIs or incompatible environment, stop and explain alternatives rather than fabricating output or silently changing compiler versions.

At completion, report files created/modified, actual compiler outputs, generated SSA, supported constructors/opcodes, lowering rules, commands and test results, omitted components, blockers and decisions requiring approval.

**Stop after Experiment 01. Do not proceed to Experiment 02 without explicit researcher approval.**
