(* Native oracle: source-level list inputs and output, no runtime Obj inspection. *)
let () = try while true do
  let values = List.map int_of_string (String.split_on_char ' ' (read_line ())) in
  match values with
  | x :: xs ->
      let result = Example.make x xs in
      assert (match result with _ :: tail -> tail == xs | [] -> false);
      print_endline ("[" ^ String.concat ";" (List.map string_of_int result) ^ "]")
  | [] -> failwith "missing scalar input"
done with End_of_file -> ()
