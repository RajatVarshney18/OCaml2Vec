let () = try while true do
  Scanf.sscanf (read_line ()) "%d %d" (fun x y ->
    List.iter (fun f -> Printf.printf "%d\n" (f x y))
      [Example.add; Example.direct; Example.nested; Example.bound;
       Example.branches; Example.operands; Example.constants])
done with End_of_file -> ()
