let () = try while true do
  let line=read_line() in
  let x,y=Scanf.sscanf line "%d %d" (fun x y->x,y) in
  let result=try "ok:" ^ string_of_int(Example.compute x y) with
    Exit -> "raise:Exit" | Not_found -> "raise:Not_found" | Example.E n -> Printf.sprintf "raise:E:%d" n | Example.Stop -> "raise:Stop" in
  print_endline result
done with End_of_file -> ()
