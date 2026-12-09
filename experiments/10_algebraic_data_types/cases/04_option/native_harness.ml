let () = try while true do
  let line = read_line () in
  Scanf.sscanf line "%d %d" (fun x y ->
    let result = string_of_int (Example.compute x y) in print_endline result)
done with End_of_file -> ()
