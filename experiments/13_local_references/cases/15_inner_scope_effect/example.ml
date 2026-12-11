let compute x y = let outer = ref x in
  (let inner = ref y in incr inner; outer := !outer + !inner); !outer
