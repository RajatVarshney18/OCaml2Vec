(* Main conditional example, compiled by the stock compiler. *)
let () =
  try
    while true do
      Scanf.sscanf (read_line ()) "%d %d" (fun x y ->
        Printf.printf "%d\n" (Example.choose x y))
    done
  with End_of_file -> ()
