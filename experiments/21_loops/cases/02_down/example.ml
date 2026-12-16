let compute x y = let s = ref x in for i = (y land 7) downto 1 do s := !s - i done; !s
