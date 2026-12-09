let compute default xs = match xs with
  | [] -> default
  | [only] -> only
  | first :: second :: _ -> first + second
