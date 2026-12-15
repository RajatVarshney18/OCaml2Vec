let rec pipeline fs x = match fs with
  | [] -> x
  | f :: rest -> pipeline rest (f x)
let compute x y = pipeline [(fun z -> z + x); (fun z -> z - y)] x
