let int = string_of_int
let pair (x,y) = "("^int x^","^int y^")"
let () = try while true do Scanf.sscanf (read_line()) "%d %d" (fun x y ->
 let p=(x,y) in
 let a,b,c=Example.triple x y in
 let left,right=Example.nested x y in
 let n,flag=Example.mixed x y in
 List.iter print_endline [pair(Example.pair x y);int(Example.first p);int(Example.second p);
 int(Example.sum p);"("^int a^","^int b^","^int c^")";
 "("^pair left^","^pair right^")";"("^int n^","^(if flag then "1" else "0")^")";
 pair(Example.swap p);int(Example.bound x y);pair(Example.choose x y);int(Example.eliminated x y)])
 done with End_of_file -> ()
