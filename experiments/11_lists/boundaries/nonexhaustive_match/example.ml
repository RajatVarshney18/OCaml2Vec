(* Deliberately partial: test the unsupported Match_failure path. *)
let compute xs = (match xs with head :: _ -> head) [@@warning "-8"]
