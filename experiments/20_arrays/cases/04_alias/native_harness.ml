let () = try while true do
  let line=read_line() in
  let x,y=Scanf.sscanf line "%d %d" (fun x y->x,y) in
  let result=try "ok:" ^ string_of_int(Example.compute x y) with
    Invalid_argument _ -> "raise:Invalid_argument" | Exit -> "raise:Exit" | Not_found -> "raise:Not_found" in
  print_endline result
done with End_of_file -> ()
