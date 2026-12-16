let compute x y = let a = ref x and b = ref y in for _i = 1 to (x land 7) do let t = !a in a := !b; b := t done; !a - !b
