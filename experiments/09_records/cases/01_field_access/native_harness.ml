let () = try while true do
  Scanf.sscanf (read_line ()) "%d %d" (fun x y ->
    let p : Example.point = { x; y } in
    let result = Example.compute p in
    assert (p.x = x && p.y = y);
    print_endline (string_of_int result))
done with End_of_file -> ()
