let compute x y = let s = ref x in try for i = 0 to 5 do if i = (y land 7) then raise Exit; s := !s + i done; !s with Exit -> !s
