let compute x y = let s = ref x in for i = 1 to (y land 3) do for j = 1 to i do s := !s + j done done; !s
