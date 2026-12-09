let[@inline never] add x y = x+y
let compute x y = let r = ref x in r := add !r y; !r
