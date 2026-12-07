let () = try while true do
  let n = int_of_string (read_line ()) in
  Printf.printf "%d\n" (Example.factorial n)
done with End_of_file -> ()
