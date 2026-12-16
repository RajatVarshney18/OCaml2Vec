let compute x y = let s = ref x in for i = 0 to (y land 7) do if i land 1 = 0 then s := !s + i done; !s
