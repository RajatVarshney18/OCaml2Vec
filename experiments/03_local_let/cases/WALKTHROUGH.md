# Experiment 03 — let-binding walkthrough

Generated from the actual source and compiler-derived files by `generate_cases.sh`.

See [README.md](README.md) for coverage, interpretation, validation and limitations.

## 01_constant_binding

Source:

```ocaml
let compute x y =
  let offset = 7 in
  x + y + offset
```

Actual compact Cmm (debug information abbreviated):

```text
Cop (Caddi,
  [Cop (Caddi,
     [Cvar x/269; Cvar y/270],
     dbg);
   Cconst_int (13, dbg)],
  dbg)
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, 13
    ret %t1
}
```

Validation:

```text
01_constant_binding: native compute 2 3 = 12; tagged Cmm = SSA = 25
PASS 01_constant_binding: 0 Clet, 0 Csequence, 0 discarded void, 2 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```

## 02_parameter_alias

Source:

```ocaml
let compute (x : int) (_y : int) =
  let alias = x in
  alias
```

Actual compact Cmm (debug information abbreviated):

```text
Cvar x/269
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %_y_270 {mach_type: val}) -> {mach_type: val} {
entry:
    ret %x_269
}
```

Validation:

```text
02_parameter_alias: native compute 2 3 = 2; tagged Cmm = SSA = 5
PASS 02_parameter_alias: 0 Clet, 0 Csequence, 0 discarded void, 0 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```

## 03_alias_chain

Source:

```ocaml
let compute x y =
  let sum = x + y in
  let first = sum in
  let second = first in
  second * sum
```

Actual compact Cmm (debug information abbreviated):

```text
Clet (sum/271,
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg),
  Cop (Caddi,
    [Cop (Cmuli,
       [Cop (Caddi,
          [Cvar sum/271; Cconst_int (-1, dbg)],
          dbg);
        Cop (Casr,
          [Cvar sum/271; Cconst_int (1, dbg)],
          dbg)],
       dbg);
     Cconst_int (1, dbg)],
    dbg))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Casr %t1, 1
    %t3 {mach_type: int} = Caddi %t1, -1
    %t4 {mach_type: int} = Cmuli %t3, %t2
    %t5 {mach_type: int} = Caddi %t4, 1
    ret %t5
}
```

Validation:

```text
03_alias_chain: native compute 2 3 = 25; tagged Cmm = SSA = 51
PASS 03_alias_chain: 1 Clet, 0 Csequence, 0 discarded void, 6 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```

## 04_chained_bindings

Source:

```ocaml
let compute x y =
  let sum = x + y in
  let square = sum * sum in
  square + sum
```

Actual compact Cmm (debug information abbreviated):

```text
Clet (sum/271,
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg),
  Clet (square/272,
    Cop (Caddi,
      [Cop (Cmuli,
         [Cop (Caddi,
            [Cvar sum/271; Cconst_int (-1, dbg)],
            dbg);
          Cop (Casr,
            [Cvar sum/271; Cconst_int (1, dbg)],
            dbg)],
         dbg);
       Cconst_int (1, dbg)],
      dbg),
    Cop (Caddi,
      [Cop (Caddi,
         [Cvar square/272; Cvar sum/271],
         dbg);
       Cconst_int (-1, dbg)],
      dbg)))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Casr %t1, 1
    %t3 {mach_type: int} = Caddi %t1, -1
    %t4 {mach_type: int} = Cmuli %t3, %t2
    %t5 {mach_type: int} = Caddi %t4, 1
    %t6 {mach_type: int} = Caddi %t5, %t1
    %t7 {mach_type: int} = Caddi %t6, -1
    ret %t7
}
```

Validation:

```text
04_chained_bindings: native compute 2 3 = 30; tagged Cmm = SSA = 61
PASS 04_chained_bindings: 2 Clet, 0 Csequence, 0 discarded void, 8 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```

## 05_parameter_shadowing

Source:

```ocaml
let compute x y =
  let x = x + y in
  x * x
```

Actual compact Cmm (debug information abbreviated):

```text
Clet (x/271,
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg),
  Cop (Caddi,
    [Cop (Cmuli,
       [Cop (Caddi,
          [Cvar x/271; Cconst_int (-1, dbg)],
          dbg);
        Cop (Casr,
          [Cvar x/271; Cconst_int (1, dbg)],
          dbg)],
       dbg);
     Cconst_int (1, dbg)],
    dbg))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Casr %t1, 1
    %t3 {mach_type: int} = Caddi %t1, -1
    %t4 {mach_type: int} = Cmuli %t3, %t2
    %t5 {mach_type: int} = Caddi %t4, 1
    ret %t5
}
```

Validation:

```text
05_parameter_shadowing: native compute 2 3 = 25; tagged Cmm = SSA = 51
PASS 05_parameter_shadowing: 1 Clet, 0 Csequence, 0 discarded void, 6 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```

## 06_local_shadowing

Source:

```ocaml
let compute x y =
  let value = x + y in
  let value = value * value in
  value * value + y
```

Actual compact Cmm (debug information abbreviated):

```text
Clet (value/271,
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg),
  Clet (value/272,
    Cop (Caddi,
      [Cop (Cmuli,
         [Cop (Caddi,
            [Cvar value/271; Cconst_int (-1, dbg)],
            dbg);
          Cop (Casr,
            [Cvar value/271; Cconst_int (1, dbg)],
            dbg)],
         dbg);
       Cconst_int (1, dbg)],
      dbg),
    Cop (Caddi,
      [Cop (Cmuli,
         [Cop (Caddi,
            [Cvar value/272; Cconst_int (-1, dbg)],
            dbg);
          Cop (Casr,
            [Cvar value/272; Cconst_int (1, dbg)],
            dbg)],
         dbg);
       Cvar y/270],
      dbg)))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Casr %t1, 1
    %t3 {mach_type: int} = Caddi %t1, -1
    %t4 {mach_type: int} = Cmuli %t3, %t2
    %t5 {mach_type: int} = Caddi %t4, 1
    %t6 {mach_type: int} = Casr %t5, 1
    %t7 {mach_type: int} = Caddi %t5, -1
    %t8 {mach_type: int} = Cmuli %t7, %t6
    %t9 {mach_type: int} = Caddi %t8, %y_270
    ret %t9
}
```

Validation:

```text
06_local_shadowing: native compute 2 3 = 628; tagged Cmm = SSA = 1257
PASS 06_local_shadowing: 2 Clet, 0 Csequence, 0 discarded void, 10 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```

## 07_nested_rhs

Source:

```ocaml
let compute x y =
  let result =
    let sum = x + y in
    sum * sum
  in
  result + result
```

Actual compact Cmm (debug information abbreviated):

```text
Clet (result/271,
  Clet (sum/272,
    Cop (Caddi,
      [Cop (Caddi,
         [Cvar x/269; Cvar y/270],
         dbg);
       Cconst_int (-1, dbg)],
      dbg),
    Cop (Caddi,
      [Cop (Cmuli,
         [Cop (Caddi,
            [Cvar sum/272; Cconst_int (-1, dbg)],
            dbg);
          Cop (Casr,
            [Cvar sum/272; Cconst_int (1, dbg)],
            dbg)],
         dbg);
       Cconst_int (1, dbg)],
      dbg)),
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar result/271; Cvar result/271],
       dbg);
     Cconst_int (-1, dbg)],
    dbg))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Casr %t1, 1
    %t3 {mach_type: int} = Caddi %t1, -1
    %t4 {mach_type: int} = Cmuli %t3, %t2
    %t5 {mach_type: int} = Caddi %t4, 1
    %t6 {mach_type: int} = Caddi %t5, %t5
    %t7 {mach_type: int} = Caddi %t6, -1
    ret %t7
}
```

Validation:

```text
07_nested_rhs: native compute 2 3 = 50; tagged Cmm = SSA = 101
PASS 07_nested_rhs: 2 Clet, 0 Csequence, 0 discarded void, 8 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```

## 08_scope_restoration

Source:

```ocaml
let compute x y =
  let value = x + y in
  let inner =
    let value = value * y in
    value * value
  in
  inner + value
```

Actual compact Cmm (debug information abbreviated):

```text
Clet (value/271,
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg),
  Clet (inner/272,
    Clet (value/273,
      Cop (Caddi,
        [Cop (Cmuli,
           [Cop (Caddi,
              [Cvar value/271; Cconst_int (-1, dbg)],
              dbg);
            Cop (Casr,
              [Cvar y/270; Cconst_int (1, dbg)],
              dbg)],
           dbg);
         Cconst_int (1, dbg)],
        dbg),
      Cop (Caddi,
        [Cop (Cmuli,
           [Cop (Caddi,
              [Cvar value/273; Cconst_int (-1, dbg)],
              dbg);
            Cop (Casr,
              [Cvar value/273; Cconst_int (1, dbg)],
              dbg)],
           dbg);
         Cconst_int (1, dbg)],
        dbg)),
    Cop (Caddi,
      [Cop (Caddi,
         [Cvar inner/272; Cvar value/271],
         dbg);
       Cconst_int (-1, dbg)],
      dbg)))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Casr %y_270, 1
    %t3 {mach_type: int} = Caddi %t1, -1
    %t4 {mach_type: int} = Cmuli %t3, %t2
    %t5 {mach_type: int} = Caddi %t4, 1
    %t6 {mach_type: int} = Casr %t5, 1
    %t7 {mach_type: int} = Caddi %t5, -1
    %t8 {mach_type: int} = Cmuli %t7, %t6
    %t9 {mach_type: int} = Caddi %t8, 1
    %t10 {mach_type: int} = Caddi %t9, %t1
    %t11 {mach_type: int} = Caddi %t10, -1
    ret %t11
}
```

Validation:

```text
08_scope_restoration: native compute 2 3 = 230; tagged Cmm = SSA = 461
PASS 08_scope_restoration: 3 Clet, 0 Csequence, 0 discarded void, 12 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```

## 09_simultaneous_bindings

Source:

```ocaml
let compute x y =
  let a = x + y and b = x * y in
  a * a + b * b
```

Actual compact Cmm (debug information abbreviated):

```text
Clet (a/271,
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg),
  Clet (b/272,
    Cop (Caddi,
      [Cop (Cmuli,
         [Cop (Caddi,
            [Cvar x/269; Cconst_int (-1, dbg)],
            dbg);
          Cop (Casr,
            [Cvar y/270; Cconst_int (1, dbg)],
            dbg)],
         dbg);
       Cconst_int (1, dbg)],
      dbg),
    Cop (Caddi,
      [Cop (Caddi,
         [Cop (Cmuli,
            [Cop (Caddi,
               [Cvar a/271; Cconst_int (-1, dbg)],
               dbg);
             Cop (Casr,
               [Cvar a/271; Cconst_int (1, dbg)],
               dbg)],
            dbg);
          Cop (Cmuli,
            [Cop (Caddi,
               [Cvar b/272; Cconst_int (-1, dbg)],
               dbg);
             Cop (Casr,
               [Cvar b/272; Cconst_int (1, dbg)],
               dbg)],
            dbg)],
         dbg);
       Cconst_int (1, dbg)],
      dbg)))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Casr %y_270, 1
    %t3 {mach_type: int} = Caddi %x_269, -1
    %t4 {mach_type: int} = Cmuli %t3, %t2
    %t5 {mach_type: int} = Caddi %t4, 1
    %t6 {mach_type: int} = Casr %t5, 1
    %t7 {mach_type: int} = Caddi %t5, -1
    %t8 {mach_type: int} = Cmuli %t7, %t6
    %t9 {mach_type: int} = Casr %t1, 1
    %t10 {mach_type: int} = Caddi %t1, -1
    %t11 {mach_type: int} = Cmuli %t10, %t9
    %t12 {mach_type: int} = Caddi %t11, %t8
    %t13 {mach_type: int} = Caddi %t12, 1
    ret %t13
}
```

Validation:

```text
09_simultaneous_bindings: native compute 2 3 = 61; tagged Cmm = SSA = 123
PASS 09_simultaneous_bindings: 2 Clet, 0 Csequence, 0 discarded void, 14 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```

## 10_simultaneous_shadowing

Source:

```ocaml
let compute x y =
  let x = x + y and previous = x in
  x * previous
```

Actual compact Cmm (debug information abbreviated):

```text
Clet (x/271,
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg),
  Cop (Caddi,
    [Cop (Cmuli,
       [Cop (Caddi,
          [Cvar x/271; Cconst_int (-1, dbg)],
          dbg);
        Cop (Casr,
          [Cvar x/269; Cconst_int (1, dbg)],
          dbg)],
       dbg);
     Cconst_int (1, dbg)],
    dbg))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Casr %x_269, 1
    %t3 {mach_type: int} = Caddi %t1, -1
    %t4 {mach_type: int} = Cmuli %t3, %t2
    %t5 {mach_type: int} = Caddi %t4, 1
    ret %t5
}
```

Validation:

```text
10_simultaneous_shadowing: native compute 2 3 = 10; tagged Cmm = SSA = 21
PASS 10_simultaneous_shadowing: 1 Clet, 0 Csequence, 0 discarded void, 6 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```

## 11_unused_binding

Source:

```ocaml
let compute x y =
  let _unused = x * y in
  x + y
```

Actual compact Cmm (debug information abbreviated):

```text
Clet (_unused/271,
  Cop (Caddi,
    [Cop (Cmuli,
       [Cop (Caddi,
          [Cvar x/269; Cconst_int (-1, dbg)],
          dbg);
        Cop (Casr,
          [Cvar y/270; Cconst_int (1, dbg)],
          dbg)],
       dbg);
     Cconst_int (1, dbg)],
    dbg),
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Casr %y_270, 1
    %t1 {mach_type: int} = Caddi %x_269, -1
    %t2 {mach_type: int} = Cmuli %t1, %t0
    %t3 {mach_type: int} = Caddi %t2, 1
    %t4 {mach_type: int} = Caddi %x_269, %y_270
    %t5 {mach_type: int} = Caddi %t4, -1
    ret %t5
}
```

Validation:

```text
11_unused_binding: native compute 2 3 = 5; tagged Cmm = SSA = 11
PASS 11_unused_binding: 1 Clet, 0 Csequence, 0 discarded void, 6 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```

## 12_wildcard_binding

Source:

```ocaml
let compute x y =
  let _ = x * y in
  x + y
```

Actual compact Cmm (debug information abbreviated):

```text
Csequence (
  Csequence (
    Cop (Caddi,
      [Cop (Cmuli,
         [Cop (Caddi,
            [Cvar x/269; Cconst_int (-1, dbg)],
            dbg);
          Cop (Casr,
            [Cvar y/270; Cconst_int (1, dbg)],
            dbg)],
         dbg);
       Cconst_int (1, dbg)],
      dbg),
    Ctuple []),
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Casr %y_270, 1
    %t1 {mach_type: int} = Caddi %x_269, -1
    %t2 {mach_type: int} = Cmuli %t1, %t0
    %t3 {mach_type: int} = Caddi %t2, 1
    %t4 {mach_type: int} = Caddi %x_269, %y_270
    %t5 {mach_type: int} = Caddi %t4, -1
    ret %t5
}
```

Validation:

```text
12_wildcard_binding: native compute 2 3 = 5; tagged Cmm = SSA = 11
PASS 12_wildcard_binding: 0 Clet, 2 Csequence, 1 discarded void, 6 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```

## 13_type_annotation

Source:

```ocaml
let compute x y =
  let (sum : int) = x + y in
  sum * sum
```

Actual compact Cmm (debug information abbreviated):

```text
Clet (sum/271,
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg),
  Cop (Caddi,
    [Cop (Cmuli,
       [Cop (Caddi,
          [Cvar sum/271; Cconst_int (-1, dbg)],
          dbg);
        Cop (Casr,
          [Cvar sum/271; Cconst_int (1, dbg)],
          dbg)],
       dbg);
     Cconst_int (1, dbg)],
    dbg))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Casr %t1, 1
    %t3 {mach_type: int} = Caddi %t1, -1
    %t4 {mach_type: int} = Cmuli %t3, %t2
    %t5 {mach_type: int} = Caddi %t4, 1
    ret %t5
}
```

Validation:

```text
13_type_annotation: native compute 2 3 = 25; tagged Cmm = SSA = 51
PASS 13_type_annotation: 1 Clet, 0 Csequence, 0 discarded void, 6 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```

## 14_alias_pattern

Source:

```ocaml
let compute x y =
  let (value as alias) = x + y in
  value * alias
```

Actual compact Cmm (debug information abbreviated):

```text
Clet (alias/272,
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg),
  Cop (Caddi,
    [Cop (Cmuli,
       [Cop (Caddi,
          [Cvar alias/272; Cconst_int (-1, dbg)],
          dbg);
        Cop (Casr,
          [Cvar alias/272; Cconst_int (1, dbg)],
          dbg)],
       dbg);
     Cconst_int (1, dbg)],
    dbg))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Casr %t1, 1
    %t3 {mach_type: int} = Caddi %t1, -1
    %t4 {mach_type: int} = Cmuli %t3, %t2
    %t5 {mach_type: int} = Caddi %t4, 1
    ret %t5
}
```

Validation:

```text
14_alias_pattern: native compute 2 3 = 25; tagged Cmm = SSA = 51
PASS 14_alias_pattern: 1 Clet, 0 Csequence, 0 discarded void, 6 SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; 1100 native/Cmm/SSA comparisons.
```
