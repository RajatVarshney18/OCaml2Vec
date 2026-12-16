let compute x y = let s = ref 0 in for _i = 1 to (y land 3) do s := x done; !s
