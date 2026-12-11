let () = try while true do
  Scanf.sscanf (read_line ()) "%d %d" (fun x y -> Printf.printf "%d\n" (Example.compute x y))
done with End_of_file -> ()
