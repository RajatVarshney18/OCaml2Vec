let () = try while true do
  let line = read_line () in
  Scanf.sscanf line "%d %d" (fun x y ->
    let result = match Example.compute x y with Red -> "0" | Green -> "1" | Blue -> "2" in print_endline result)
done with End_of_file -> ()
