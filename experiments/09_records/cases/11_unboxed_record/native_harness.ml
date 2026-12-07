let () = try while true do
  Scanf.sscanf (read_line ()) "%d %d" (fun x y ->
    let result = Example.compute x y in
    print_endline (string_of_int result.Example.value))
done with End_of_file -> ()
