let compute x y = let s = ref x in for i = 1 to (y land 7) do s := !s + i done; !s
