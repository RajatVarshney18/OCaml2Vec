let () = try while true do
  let line = read_line () in
  Scanf.sscanf line "%d %d" (fun x y ->
    let result = match Example.compute x y with Wrap n -> string_of_int n in print_endline result)
done with End_of_file -> ()
