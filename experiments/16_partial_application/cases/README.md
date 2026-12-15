# Partial application cases

- [01 two saved](01_two_saved/WALKTHROUGH.md) — Supply two arguments to combine and save both for a unary wrapper. Subtraction makes argument order observable.
- [02 two remaining](02_two_remaining/WALKTHROUGH.md) — Supply one argument to combine. Inspect the binary wrapper and the direct-entry branch in caml_apply2.
- [03 unknown](03_unknown/WALKTHROUGH.md) — The callee is unknown inside apply. Follow caml_curry2 and caml_curry2_1 to recover the saved argument.
- [04 staged](04_staged/WALKTHROUGH.md) — Apply three arguments individually. Each intermediate closure stores the previous closure and a supplied argument.
- [05 shortcut](05_shortcut/WALKTHROUGH.md) — After one argument, pass the remaining two together. The arity check selects caml_curry3_1_app.
- [06 fallback](06_fallback/WALKTHROUGH.md) — The first call returns a function. Since make has arity one, caml_apply2 calls it first and applies the returned closure to y.
- [07 reuse](07_reuse/WALKTHROUGH.md) — Apply the same saved function twice. Both calls use the same captured x.
- [08 choice](08_choice/WALKTHROUGH.md) — Select add or sub at runtime before applying one argument at a time. Positive and negative inputs exercise different code pointers.
- [09 effect](09_effect/WALKTHROUGH.md) — The first argument updates a local reference. Its value is captured before the later assignment of y.
- [10 exception](10_exception/WALKTHROUGH.md) — The final call can raise Exit through the curry helper. The enclosing handler returns x.
- [11 argument raise](11_argument_raise/WALKTHROUGH.md) — The supplied argument can raise before the partial closure exists. Check that the handler skips the later application.
- [12 captured binary](12_captured_binary/WALKTHROUGH.md) — This is the former Experiment 15 binary boundary. The returned function captures offset after the three entry fields.
- [13 apply three](13_apply_three/WALKTHROUGH.md) — Fully apply a ternary function through caml_apply3 as a control for the staged cases.
- [14 underapply two](14_underapply_two/WALKTHROUGH.md) — Give two arguments to a ternary closure through caml_apply2. Its fallback returns a unary function waiting for 7.
