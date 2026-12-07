(* Compiled and linked against the actual experiment, outside the SSA tool. *)
let () =
  try
    while true do
      let line = read_line () in
      Scanf.sscanf line "%d %d" (fun x y ->
        Printf.printf "%d\n" (Example.add x y))
    done
  with End_of_file -> ()
