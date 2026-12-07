(* Linked with the stock native compilation of Experiment 03. *)
let () =
  try
    while true do
      let line = read_line () in
      Scanf.sscanf line "%d %d" (fun x y ->
        Printf.printf "%d\n" (Example.square_sum x y))
    done
  with End_of_file -> ()
