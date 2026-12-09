let () = try while true do
  Scanf.sscanf (read_line ()) "%d %d %d" (fun x y alias ->
      ignore alias;
      let result = Example.compute x y in
      Printf.printf "%d|%s\n" !result ("-"))
done with End_of_file -> ()
