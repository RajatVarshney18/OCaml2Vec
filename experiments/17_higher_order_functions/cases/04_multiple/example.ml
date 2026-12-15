let[@inline never] compare_results f g a = f a - g a
let compute x y = compare_results (fun a -> a + x) (fun b -> b + b) y
