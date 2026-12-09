# Inline-record payload fields are in the constructor block

```ocaml
type t = Point of { x:int; y:int } | Single of int
let[@inline never] read = function Point {x;y} -> x+y | Single n -> n
let compute x y = read (if x < 0 then Single y else Point {x;y})
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
