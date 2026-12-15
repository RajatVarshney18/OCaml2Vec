let[@inline never] apply f x = f x
let[@inline never] compose f g = let h z = f (g z) in h
let compute x y =
  let h = compose (fun a -> a + x) (fun b -> b + b) in
  apply h y
