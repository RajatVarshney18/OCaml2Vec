# Experiment 04 — conditional walkthrough

Generated from the actual source and compiler-derived files by `generate_cases.sh`.

See [README.md](README.md) for coverage, interpretation, validation and limitations.

## 01_parameter_branches

Source:

```ocaml
let compute (x : int) (y : int) = if x <= y then x else y
```

Actual compact Cmm (debug information abbreviated):

```text
Cifthenelse (
  Cop (Ccmpi Cle,
    [Cvar x/269; Cvar y/270],
    dbg),
  dbg,
  Cvar x/269,
  dbg,
  Cvar y/270,
  dbg)
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Cle] %x_269, %y_270
    condbr %t0, b1, b2
b1:
    br b3
b2:
    br b3
b3:
    %t1 {mach_type: val} = phi [b1: %x_269], [b2: %y_270]
    ret %t1
}
```

Validation:

```text
01_parameter_branches: native result (2,3) = 2; tagged Cmm = SSA = 5
PASS 01_parameter_branches: 1 Cifthenelse, 4 blocks, 1 phi, 1 operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; 1100 native/Cmm/SSA results and execution traces.
```

## 02_constant_branches

Source:

```ocaml
let compute (x : int) (y : int) = if x = y then 7 else 11
```

Actual compact Cmm (debug information abbreviated):

```text
Cifthenelse (
  Cop (Ccmpi Ceq,
    [Cvar x/269; Cvar y/270],
    dbg),
  dbg,
  Cconst_int (15, dbg),
  dbg,
  Cconst_int (23, dbg),
  dbg)
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Ceq] %x_269, %y_270
    condbr %t0, b1, b2
b1:
    br b3
b2:
    br b3
b3:
    %t1 {mach_type: int} = phi [b1: 15], [b2: 23]
    ret %t1
}
```

Validation:

```text
02_constant_branches: native result (2,3) = 11; tagged Cmm = SSA = 23
PASS 02_constant_branches: 1 Cifthenelse, 4 blocks, 1 phi, 1 operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; 1100 native/Cmm/SSA results and execution traces.
```

## 03_mixed_machine_types

Source:

```ocaml
let compute x y = if x <> y then x else x + y
```

Actual compact Cmm (debug information abbreviated):

```text
Cifthenelse (
  Cop (Ccmpi Cne,
    [Cvar x/269; Cvar y/270],
    dbg),
  dbg,
  Cvar x/269,
  dbg,
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg),
  dbg)
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Cne] %x_269, %y_270
    condbr %t0, b1, b2
b1:
    br b3
b2:
    %t1 {mach_type: int} = Caddi %x_269, %y_270
    %t2 {mach_type: int} = Caddi %t1, -1
    br b3
b3:
    %t3 {mach_type: val} = phi [b1: %x_269], [b2: %t2]
    ret %t3
}
```

Validation:

```text
03_mixed_machine_types: native result (2,3) = 2; tagged Cmm = SSA = 5
PASS 03_mixed_machine_types: 1 Cifthenelse, 4 blocks, 1 phi, 3 operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; 1100 native/Cmm/SSA results and execution traces.
```

## 04_else_if

Source:

```ocaml
let compute x y =
  if x > y then x * x
  else if x = y then x + y
  else y * y
```

Actual compact Cmm (debug information abbreviated):

```text
Cifthenelse (
  Cop (Ccmpi Cgt,
    [Cvar x/269; Cvar y/270],
    dbg),
  dbg,
  Cop (Caddi,
    [Cop (Cmuli,
       [Cop (Caddi,
          [Cvar x/269; Cconst_int (-1, dbg)],
          dbg);
        Cop (Casr,
          [Cvar x/269; Cconst_int (1, dbg)],
          dbg)],
       dbg);
     Cconst_int (1, dbg)],
    dbg),
  dbg,
  Cifthenelse (
    Cop (Ccmpi Ceq,
      [Cvar x/269; Cvar y/270],
      dbg),
    dbg,
    Cop (Caddi,
      [Cop (Caddi,
         [Cvar x/269; Cvar y/270],
         dbg);
       Cconst_int (-1, dbg)],
      dbg),
    dbg,
    Cop (Caddi,
      [Cop (Cmuli,
         [Cop (Caddi,
            [Cvar y/270; Cconst_int (-1, dbg)],
            dbg);
          Cop (Casr,
            [Cvar y/270; Cconst_int (1, dbg)],
            dbg)],
         dbg);
       Cconst_int (1, dbg)],
      dbg),
    dbg),
  dbg)
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Cgt] %x_269, %y_270
    condbr %t0, b1, b2
b1:
    %t1 {mach_type: int} = Casr %x_269, 1
    %t2 {mach_type: int} = Caddi %x_269, -1
    %t3 {mach_type: int} = Cmuli %t2, %t1
    %t4 {mach_type: int} = Caddi %t3, 1
    br b3
b2:
    %t5 {mach_type: int} = Ccmpi [predicate=Ceq] %x_269, %y_270
    condbr %t5, b4, b5
b3:
    %t13 {mach_type: int} = phi [b1: %t4], [b6: %t12]
    ret %t13
b4:
    %t6 {mach_type: int} = Caddi %x_269, %y_270
    %t7 {mach_type: int} = Caddi %t6, -1
    br b6
b5:
    %t8 {mach_type: int} = Casr %y_270, 1
    %t9 {mach_type: int} = Caddi %y_270, -1
    %t10 {mach_type: int} = Cmuli %t9, %t8
    %t11 {mach_type: int} = Caddi %t10, 1
    br b6
b6:
    %t12 {mach_type: int} = phi [b4: %t7], [b5: %t11]
    br b3
}
```

Validation:

```text
04_else_if: native result (2,3) = 9; tagged Cmm = SSA = 19
PASS 04_else_if: 2 Cifthenelse, 7 blocks, 2 phi, 12 operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; 1100 native/Cmm/SSA results and execution traces.
```

## 05_nested_both_branches

Source:

```ocaml
let compute x y =
  if x < 0 then
    (if y < 0 then x + y else x * x)
  else
    (if y < 0 then y * y else x * y)
```

Actual compact Cmm (debug information abbreviated):

```text
Cifthenelse (
  Cop (Ccmpi Clt,
    [Cvar x/269; Cconst_int (1, dbg)],
    dbg),
  dbg,
  Cifthenelse (
    Cop (Ccmpi Clt,
      [Cvar y/270; Cconst_int (1, dbg)],
      dbg),
    dbg,
    Cop (Caddi,
      [Cop (Caddi,
         [Cvar x/269; Cvar y/270],
         dbg);
       Cconst_int (-1, dbg)],
      dbg),
    dbg,
    Cop (Caddi,
      [Cop (Cmuli,
         [Cop (Caddi,
            [Cvar x/269; Cconst_int (-1, dbg)],
            dbg);
          Cop (Casr,
            [Cvar x/269; Cconst_int (1, dbg)],
            dbg)],
         dbg);
       Cconst_int (1, dbg)],
      dbg),
    dbg),
  dbg,
  Cifthenelse (
    Cop (Ccmpi Clt,
      [Cvar y/270; Cconst_int (1, dbg)],
      dbg),
    dbg,
    Cop (Caddi,
      [Cop (Cmuli,
         [Cop (Caddi,
            [Cvar y/270; Cconst_int (-1, dbg)],
            dbg);
          Cop (Casr,
            [Cvar y/270; Cconst_int (1, dbg)],
            dbg)],
         dbg);
       Cconst_int (1, dbg)],
      dbg),
    dbg,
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
    dbg),
  dbg)
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Clt] %x_269, 1
    condbr %t0, b1, b2
b1:
    %t1 {mach_type: int} = Ccmpi [predicate=Clt] %y_270, 1
    condbr %t1, b4, b5
b2:
    %t9 {mach_type: int} = Ccmpi [predicate=Clt] %y_270, 1
    condbr %t9, b7, b8
b3:
    %t19 {mach_type: int} = phi [b6: %t8], [b9: %t18]
    ret %t19
b4:
    %t2 {mach_type: int} = Caddi %x_269, %y_270
    %t3 {mach_type: int} = Caddi %t2, -1
    br b6
b5:
    %t4 {mach_type: int} = Casr %x_269, 1
    %t5 {mach_type: int} = Caddi %x_269, -1
    %t6 {mach_type: int} = Cmuli %t5, %t4
    %t7 {mach_type: int} = Caddi %t6, 1
    br b6
b6:
    %t8 {mach_type: int} = phi [b4: %t3], [b5: %t7]
    br b3
b7:
    %t10 {mach_type: int} = Casr %y_270, 1
    %t11 {mach_type: int} = Caddi %y_270, -1
    %t12 {mach_type: int} = Cmuli %t11, %t10
    %t13 {mach_type: int} = Caddi %t12, 1
    br b9
b8:
    %t14 {mach_type: int} = Casr %y_270, 1
    %t15 {mach_type: int} = Caddi %x_269, -1
    %t16 {mach_type: int} = Cmuli %t15, %t14
    %t17 {mach_type: int} = Caddi %t16, 1
    br b9
b9:
    %t18 {mach_type: int} = phi [b7: %t13], [b8: %t17]
    br b3
}
```

Validation:

```text
05_nested_both_branches: native result (2,3) = 6; tagged Cmm = SSA = 13
PASS 05_nested_both_branches: 3 Cifthenelse, 10 blocks, 3 phi, 17 operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; 1100 native/Cmm/SSA results and execution traces.
```

## 06_branch_local_bindings

Source:

```ocaml
let compute x y =
  let sum = x + y in
  if x >= y then
    let sum = sum * x in sum * sum
  else
    let sum = sum * y in sum * sum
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
  Cifthenelse (
    Cop (Ccmpi Cge,
      [Cvar x/269; Cvar y/270],
      dbg),
    dbg,
    Clet (sum/272,
      Cop (Caddi,
        [Cop (Cmuli,
           [Cop (Caddi,
              [Cvar sum/271; Cconst_int (-1, dbg)],
              dbg);
            Cop (Casr,
              [Cvar x/269; Cconst_int (1, dbg)],
              dbg)],
           dbg);
         Cconst_int (1, dbg)],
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
    dbg,
    Clet (sum/273,
      Cop (Caddi,
        [Cop (Cmuli,
           [Cop (Caddi,
              [Cvar sum/271; Cconst_int (-1, dbg)],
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
              [Cvar sum/273; Cconst_int (-1, dbg)],
              dbg);
            Cop (Casr,
              [Cvar sum/273; Cconst_int (1, dbg)],
              dbg)],
           dbg);
         Cconst_int (1, dbg)],
        dbg)),
    dbg))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Ccmpi [predicate=Cge] %x_269, %y_270
    condbr %t2, b1, b2
b1:
    %t3 {mach_type: int} = Casr %x_269, 1
    %t4 {mach_type: int} = Caddi %t1, -1
    %t5 {mach_type: int} = Cmuli %t4, %t3
    %t6 {mach_type: int} = Caddi %t5, 1
    %t7 {mach_type: int} = Casr %t6, 1
    %t8 {mach_type: int} = Caddi %t6, -1
    %t9 {mach_type: int} = Cmuli %t8, %t7
    %t10 {mach_type: int} = Caddi %t9, 1
    br b3
b2:
    %t11 {mach_type: int} = Casr %y_270, 1
    %t12 {mach_type: int} = Caddi %t1, -1
    %t13 {mach_type: int} = Cmuli %t12, %t11
    %t14 {mach_type: int} = Caddi %t13, 1
    %t15 {mach_type: int} = Casr %t14, 1
    %t16 {mach_type: int} = Caddi %t14, -1
    %t17 {mach_type: int} = Cmuli %t16, %t15
    %t18 {mach_type: int} = Caddi %t17, 1
    br b3
b3:
    %t19 {mach_type: int} = phi [b1: %t10], [b2: %t18]
    ret %t19
}
```

Validation:

```text
06_branch_local_bindings: native result (2,3) = 225; tagged Cmm = SSA = 451
PASS 06_branch_local_bindings: 1 Cifthenelse, 4 blocks, 1 phi, 19 operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; 1100 native/Cmm/SSA results and execution traces.
```

## 07_bound_conditional

Source:

```ocaml
let compute x y =
  let selected = if x < y then x + y else x * y in
  selected * selected
```

Actual compact Cmm (debug information abbreviated):

```text
Clet (selected/271,
  Cifthenelse (
    Cop (Ccmpi Clt,
      [Cvar x/269; Cvar y/270],
      dbg),
    dbg,
    Cop (Caddi,
      [Cop (Caddi,
         [Cvar x/269; Cvar y/270],
         dbg);
       Cconst_int (-1, dbg)],
      dbg),
    dbg,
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
    dbg),
  Cop (Caddi,
    [Cop (Cmuli,
       [Cop (Caddi,
          [Cvar selected/271; Cconst_int (-1, dbg)],
          dbg);
        Cop (Casr,
          [Cvar selected/271; Cconst_int (1, dbg)],
          dbg)],
       dbg);
     Cconst_int (1, dbg)],
    dbg))
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Clt] %x_269, %y_270
    condbr %t0, b1, b2
b1:
    %t1 {mach_type: int} = Caddi %x_269, %y_270
    %t2 {mach_type: int} = Caddi %t1, -1
    br b3
b2:
    %t3 {mach_type: int} = Casr %y_270, 1
    %t4 {mach_type: int} = Caddi %x_269, -1
    %t5 {mach_type: int} = Cmuli %t4, %t3
    %t6 {mach_type: int} = Caddi %t5, 1
    br b3
b3:
    %t7 {mach_type: int} = phi [b1: %t2], [b2: %t6]
    %t8 {mach_type: int} = Casr %t7, 1
    %t9 {mach_type: int} = Caddi %t7, -1
    %t10 {mach_type: int} = Cmuli %t9, %t8
    %t11 {mach_type: int} = Caddi %t10, 1
    ret %t11
}
```

Validation:

```text
07_bound_conditional: native result (2,3) = 25; tagged Cmm = SSA = 51
PASS 07_bound_conditional: 1 Cifthenelse, 4 blocks, 1 phi, 11 operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; 1100 native/Cmm/SSA results and execution traces.
```

## 08_conditional_operands

Source:

```ocaml
let compute x y =
  (if x < y then x else y) + (if x = y then x + y else x * y)
```

Actual compact Cmm (debug information abbreviated):

```text
Cop (Caddi,
  [Cop (Caddi,
     [Cifthenelse (
        Cop (Ccmpi Clt,
          [Cvar x/269; Cvar y/270],
          dbg),
        dbg,
        Cvar x/269,
        dbg,
        Cvar y/270,
        dbg);
      Cifthenelse (
        Cop (Ccmpi Ceq,
          [Cvar x/269; Cvar y/270],
          dbg),
        dbg,
        Cop (Caddi,
          [Cop (Caddi,
             [Cvar x/269; Cvar y/270],
             dbg);
           Cconst_int (-1, dbg)],
          dbg),
        dbg,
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
        dbg)],
     dbg);
   Cconst_int (-1, dbg)],
  dbg)
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Ceq] %x_269, %y_270
    condbr %t0, b1, b2
b1:
    %t1 {mach_type: int} = Caddi %x_269, %y_270
    %t2 {mach_type: int} = Caddi %t1, -1
    br b3
b2:
    %t3 {mach_type: int} = Casr %y_270, 1
    %t4 {mach_type: int} = Caddi %x_269, -1
    %t5 {mach_type: int} = Cmuli %t4, %t3
    %t6 {mach_type: int} = Caddi %t5, 1
    br b3
b3:
    %t7 {mach_type: int} = phi [b1: %t2], [b2: %t6]
    %t8 {mach_type: int} = Ccmpi [predicate=Clt] %x_269, %y_270
    condbr %t8, b4, b5
b4:
    br b6
b5:
    br b6
b6:
    %t9 {mach_type: val} = phi [b4: %x_269], [b5: %y_270]
    %t10 {mach_type: int} = Caddi %t9, %t7
    %t11 {mach_type: int} = Caddi %t10, -1
    ret %t11
}
```

Validation:

```text
08_conditional_operands: native result (2,3) = 8; tagged Cmm = SSA = 17
PASS 08_conditional_operands: 2 Cifthenelse, 7 blocks, 2 phi, 10 operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; 1100 native/Cmm/SSA results and execution traces.
```

## 09_discarded_conditional

Source:

```ocaml
let compute x y =
  let _ = if x < y then x * x else y * y in
  x + y
```

Actual compact Cmm (debug information abbreviated):

```text
Csequence (
  Cifthenelse (
    Cop (Ccmpi Clt,
      [Cvar x/269; Cvar y/270],
      dbg),
    dbg,
    Csequence (
      Cop (Caddi,
        [Cop (Cmuli,
           [Cop (Caddi,
              [Cvar x/269; Cconst_int (-1, dbg)],
              dbg);
            Cop (Casr,
              [Cvar x/269; Cconst_int (1, dbg)],
              dbg)],
           dbg);
         Cconst_int (1, dbg)],
        dbg),
      Ctuple []),
    dbg,
    Csequence (
      Cop (Caddi,
        [Cop (Cmuli,
           [Cop (Caddi,
              [Cvar y/270; Cconst_int (-1, dbg)],
              dbg);
            Cop (Casr,
              [Cvar y/270; Cconst_int (1, dbg)],
              dbg)],
           dbg);
         Cconst_int (1, dbg)],
        dbg),
      Ctuple []),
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
    %t0 {mach_type: int} = Ccmpi [predicate=Clt] %x_269, %y_270
    condbr %t0, b1, b2
b1:
    %t1 {mach_type: int} = Casr %x_269, 1
    %t2 {mach_type: int} = Caddi %x_269, -1
    %t3 {mach_type: int} = Cmuli %t2, %t1
    %t4 {mach_type: int} = Caddi %t3, 1
    br b3
b2:
    %t5 {mach_type: int} = Casr %y_270, 1
    %t6 {mach_type: int} = Caddi %y_270, -1
    %t7 {mach_type: int} = Cmuli %t6, %t5
    %t8 {mach_type: int} = Caddi %t7, 1
    br b3
b3:
    %t9 {mach_type: int} = Caddi %x_269, %y_270
    %t10 {mach_type: int} = Caddi %t9, -1
    ret %t10
}
```

Validation:

```text
09_discarded_conditional: native result (2,3) = 5; tagged Cmm = SSA = 11
PASS 09_discarded_conditional: 1 Cifthenelse, 4 blocks, 0 phi, 11 operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; 1100 native/Cmm/SSA results and execution traces.
```

## 10_constant_condition

Source:

```ocaml
let compute x y = if true then x + y else x * y
```

Actual compact Cmm (debug information abbreviated):

```text
Cop (Caddi,
  [Cop (Caddi,
     [Cvar x/269; Cvar y/270],
     dbg);
   Cconst_int (-1, dbg)],
  dbg)
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    ret %t1
}
```

Validation:

```text
10_constant_condition: native result (2,3) = 5; tagged Cmm = SSA = 11
PASS 10_constant_condition: 0 Cifthenelse, 1 blocks, 0 phi, 2 operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; 1100 native/Cmm/SSA results and execution traces.
```

## 11_conditional_condition

Source:

```ocaml
let compute x y =
  if (if x < y then x + y else x * y) < 0 then x else y
```

Actual compact Cmm (debug information abbreviated):

```text
Cifthenelse (
  Cop (Ccmpi Clt,
    [Cifthenelse (
       Cop (Ccmpi Clt,
         [Cvar x/269; Cvar y/270],
         dbg),
       dbg,
       Cop (Caddi,
         [Cop (Caddi,
            [Cvar x/269; Cvar y/270],
            dbg);
          Cconst_int (-1, dbg)],
         dbg),
       dbg,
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
       dbg);
     Cconst_int (1, dbg)],
    dbg),
  dbg,
  Cvar x/269,
  dbg,
  Cvar y/270,
  dbg)
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Clt] %x_269, %y_270
    condbr %t0, b1, b2
b1:
    %t1 {mach_type: int} = Caddi %x_269, %y_270
    %t2 {mach_type: int} = Caddi %t1, -1
    br b3
b2:
    %t3 {mach_type: int} = Casr %y_270, 1
    %t4 {mach_type: int} = Caddi %x_269, -1
    %t5 {mach_type: int} = Cmuli %t4, %t3
    %t6 {mach_type: int} = Caddi %t5, 1
    br b3
b3:
    %t7 {mach_type: int} = phi [b1: %t2], [b2: %t6]
    %t8 {mach_type: int} = Ccmpi [predicate=Clt] %t7, 1
    condbr %t8, b4, b5
b4:
    br b6
b5:
    br b6
b6:
    %t9 {mach_type: val} = phi [b4: %x_269], [b5: %y_270]
    ret %t9
}
```

Validation:

```text
11_conditional_condition: native result (2,3) = 3; tagged Cmm = SSA = 7
PASS 11_conditional_condition: 2 Cifthenelse, 7 blocks, 2 phi, 8 operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; 1100 native/Cmm/SSA results and execution traces.
```

## 12_identical_branches

Source:

```ocaml
let compute x y = if x < y then x + y else x + y
```

Actual compact Cmm (debug information abbreviated):

```text
Cifthenelse (
  Cop (Ccmpi Clt,
    [Cvar x/269; Cvar y/270],
    dbg),
  dbg,
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg),
  dbg,
  Cop (Caddi,
    [Cop (Caddi,
       [Cvar x/269; Cvar y/270],
       dbg);
     Cconst_int (-1, dbg)],
    dbg),
  dbg)
```

Generated SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Clt] %x_269, %y_270
    condbr %t0, b1, b2
b1:
    %t1 {mach_type: int} = Caddi %x_269, %y_270
    %t2 {mach_type: int} = Caddi %t1, -1
    br b3
b2:
    %t3 {mach_type: int} = Caddi %x_269, %y_270
    %t4 {mach_type: int} = Caddi %t3, -1
    br b3
b3:
    %t5 {mach_type: int} = phi [b1: %t2], [b2: %t4]
    ret %t5
}
```

Validation:

```text
12_identical_branches: native result (2,3) = 5; tagged Cmm = SSA = 11
PASS 12_identical_branches: 1 Cifthenelse, 4 blocks, 1 phi, 5 operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; 1100 native/Cmm/SSA results and execution traces.
```

## 13_without_else

Source:

```ocaml
let compute x y =
  let _ = if x < y then (let _ = x * x in ()) in
  x + y
```

Actual compact Cmm (debug information abbreviated):

```text
Csequence (
  Cifthenelse (
    Cop (Ccmpi Clt,
      [Cvar x/269; Cvar y/270],
      dbg),
    dbg,
    Csequence (
      Cop (Caddi,
        [Cop (Cmuli,
           [Cop (Caddi,
              [Cvar x/269; Cconst_int (-1, dbg)],
              dbg);
            Cop (Casr,
              [Cvar x/269; Cconst_int (1, dbg)],
              dbg)],
           dbg);
         Cconst_int (1, dbg)],
        dbg),
      Ctuple []),
    dbg,
    Ctuple [],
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
    %t0 {mach_type: int} = Ccmpi [predicate=Clt] %x_269, %y_270
    condbr %t0, b1, b2
b1:
    %t1 {mach_type: int} = Casr %x_269, 1
    %t2 {mach_type: int} = Caddi %x_269, -1
    %t3 {mach_type: int} = Cmuli %t2, %t1
    %t4 {mach_type: int} = Caddi %t3, 1
    br b3
b2:
    br b3
b3:
    %t5 {mach_type: int} = Caddi %x_269, %y_270
    %t6 {mach_type: int} = Caddi %t5, -1
    ret %t6
}
```

Validation:

```text
13_without_else: native result (2,3) = 5; tagged Cmm = SSA = 11
PASS 13_without_else: 1 Cifthenelse, 4 blocks, 0 phi, 7 operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; 1100 native/Cmm/SSA results and execution traces.
```
