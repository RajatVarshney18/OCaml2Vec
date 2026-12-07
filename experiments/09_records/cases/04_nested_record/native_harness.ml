let () = try while true do
  Scanf.sscanf (read_line ()) "%d %d" (fun x y ->
    let result = Example.compute x y in
    print_endline (Printf.sprintf "((%d,%d),%d)" result.Example.point.x result.Example.point.y (if result.Example.active then 1 else 0)))
done with End_of_file -> ()
