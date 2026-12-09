let () = try while true do
  let line = read_line () in
  Scanf.sscanf line "%d %d" (fun x y ->
    let result = match Example.compute x y with O (I (a,b)) -> Printf.sprintf "0(0(%d,%d))" a b | P n -> Printf.sprintf "1(%d)" n in print_endline result)
done with End_of_file -> ()
