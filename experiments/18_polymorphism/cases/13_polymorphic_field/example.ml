type ops = { run : 'a. 'a -> 'a }

let[@inline never] test ops x y =
  let p = ops.run (x,y) in
  ops.run x - snd p

let compute x y = test { run = (fun a -> a) } x y
