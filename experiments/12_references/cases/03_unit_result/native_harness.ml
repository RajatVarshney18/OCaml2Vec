let () = try while true do
  Scanf.sscanf (read_line ()) "%d %d %d" (fun x y alias ->
      ignore alias;
      let r = ref x in
      let result = Example.compute r y in
      Printf.printf "%d|%s\n" (let () = result in 0) (Printf.sprintf "%d" !r))
done with End_of_file -> ()
