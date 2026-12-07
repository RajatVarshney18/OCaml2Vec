let () = try while true do
  Scanf.sscanf (read_line ()) "%d %d" (fun x y ->
    let result = Example.compute x y in
    print_endline (let a,b = result.Example.value in Printf.sprintf "((%d,%d),%d)" a b result.Example.count))
done with End_of_file -> ()
