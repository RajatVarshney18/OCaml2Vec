let () = try while true do
  let line = read_line () in
  Scanf.sscanf line "%d %d" (fun x y ->
    let result = match Example.make x y with Empty -> "0" | Number n -> Printf.sprintf "0(%d)" n in print_endline result)
done with End_of_file -> ()
