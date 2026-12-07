(* Separately compiled against the actual Experiment 02 source. *)
let () =
  try
    while true do
      let line = read_line () in
      Scanf.sscanf line "%d %d %d" (fun x y z ->
        Printf.printf "%d\n" (Example.product_of_sums x y z))
    done
  with End_of_file -> ()
