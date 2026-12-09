let () = try while true do
  Scanf.sscanf (read_line ()) "%d %d %d" (fun x y alias ->
      ignore alias;
      let r = ref x in let s = if alias = 1 then r else ref y in
      let result = Example.compute r s in
      Printf.printf "%d|%s\n" (let () = result in 0) (Printf.sprintf "%d,%d" !r !s))
done with End_of_file -> ()
