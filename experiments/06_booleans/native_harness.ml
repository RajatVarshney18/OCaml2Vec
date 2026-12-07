let () = try while true do
  Scanf.sscanf (read_line ()) "%s %d %d %d" (fun name x y z ->
    let a = x <> 0 and b = y <> 0 and c = z <> 0 in
    if name = "boolean_condition" then Printf.printf "%d\n" (Example.boolean_condition x y)
    else let result = match name with
    | "conjunction" -> Example.conjunction a b | "disjunction" -> Example.disjunction a b
    | "negate" -> Example.negate a | "choose" -> Example.choose a b
    | "nested" -> Example.nested a b c | "bound" -> Example.bound a b
    | "equal" -> Example.equal x y | "unequal" -> Example.unequal x y
    | "less" -> Example.less x y | "less_equal" -> Example.less_equal x y
    | "greater" -> Example.greater x y | "greater_equal" -> Example.greater_equal x y
    | "positive" -> Example.positive x
    | "and_call" -> Example.and_call a y | "or_call" -> Example.or_call a y
    | "compare_and" -> Example.compare_and x y | "compare_or" -> Example.compare_or x y
    | "constant_false" -> Example.constant_false a | "constant_true" -> Example.constant_true a
    | _ -> failwith "unknown boolean test" in
    Printf.printf "%d\n" (if result then 1 else 0))
done with End_of_file -> ()
