(* Native oracle: source-level list inputs and output, no runtime Obj inspection. *)
let () = try while true do
  let values = List.map int_of_string (String.split_on_char ' ' (read_line ())) in
  match values with
  | x :: xs ->
      let result = Example.compute x xs in
      let rec drop n ys = if n = 0 then ys else match ys with _ :: tail -> drop (n-1) tail | [] -> assert false in
      assert (drop (List.length xs) result == xs);
      print_endline ("[" ^ String.concat ";" (List.map string_of_int result) ^ "]")
  | [] -> failwith "missing scalar input"
done with End_of_file -> ()
