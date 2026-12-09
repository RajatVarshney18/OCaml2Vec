(* Native oracle: source-level list inputs and output, no runtime Obj inspection. *)
let () = try while true do
  let values = List.map int_of_string (String.split_on_char ' ' (read_line ())) in
  match values with
  | x :: xs ->
      let result = Example.compute x xs in
      print_endline (if result then "1" else "0")
  | [] -> failwith "missing scalar input"
done with End_of_file -> ()
