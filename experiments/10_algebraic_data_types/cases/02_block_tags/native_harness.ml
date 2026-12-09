let () = try while true do
  let line = read_line () in
  Scanf.sscanf line "%d %d" (fun x y ->
    let result = match Example.compute x y with A n -> Printf.sprintf "0(%d)" n | B (a,b) -> Printf.sprintf "1(%d,%d)" a b | C n -> Printf.sprintf "2(%d)" n in print_endline result)
done with End_of_file -> ()
