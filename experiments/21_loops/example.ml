let compute x y =
  let total = ref x in
  let i = ref 0 in
  while !i < (y land 7) do
    total := !total + !i;
    incr i
  done;
  !total
