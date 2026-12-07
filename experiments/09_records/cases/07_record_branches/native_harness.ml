let () = try while true do
  Scanf.sscanf (read_line ()) "%d %d" (fun x y ->
    let result = Example.compute x y in
    print_endline (Printf.sprintf "(%d,%d)" result.Example.x result.Example.y))
done with End_of_file -> ()
