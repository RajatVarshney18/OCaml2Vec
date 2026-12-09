let compute (r : int ref) y =
  (if y > 0 then r := !r + y); !r
