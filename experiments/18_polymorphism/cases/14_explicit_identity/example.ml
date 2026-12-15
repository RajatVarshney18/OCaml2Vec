let[@inline never] identity : 'a. 'a -> 'a = fun a -> a

let compute x y =
  let a = identity (Some x) in
  match a with None -> y | Some n -> n - identity y
