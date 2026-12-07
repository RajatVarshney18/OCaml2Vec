open Ocaml2vec
open Arithmetic_support
let () =
  let phrases = Cmm_extract.from_file ~source_file:"example.ml" ~output_prefix:"dumps/compiled/extracted/example" in
  require (Format.asprintf "%a" Cmm_extract.print_phrases phrases = read_file "dumps/cmm/raw/example.txt") "stock Cmm mismatch";
  let functions = List.filter_map (function Cmm.Cfunction f when f.fun_args <> [] -> Some f | _ -> None) phrases in
  let irs = List.map (fun f -> let ir = Cmm_to_ssa.lower f in Ssa_validate.check ir; ir) functions in
  require (List.length irs = 20) "boolean fixture count changed";
  List.iter2 (fun f ir ->
    let nodes = Hashtbl.create 32 in
    let rec visit path = function
      | Cmm.Cop (op,args,dbg) -> Hashtbl.add nodes path (op,dbg);
          List.iteri (fun n e -> visit (path @ [n]) e) args
      | Clet (_,a,b) | Csequence (a,b) -> visit (path @ [0]) a; visit (path @ [1]) b
      | Cifthenelse (a,_,b,_,c,_) -> visit (path @ [0]) a; visit (path @ [1]) b; visit (path @ [2]) c
      | Ccatch (Nonrecursive,[(_,[],h,_)],body) -> visit (path @ [0]) body; visit (path @ [1]) h
      | Cexit (_,[]) | Cvar _ | Cconst_int _ | Cconst_symbol _ -> ()
      | _ -> failwith "unexpected boolean Cmm" in
    visit [] f.Cmm.fun_body;
    let instructions = List.concat_map (fun (b:Ssa.block) -> b.instructions) (Ssa.all_blocks ir) in
    require (List.length instructions = Hashtbl.length nodes) "lost/duplicated operation";
    List.iter (fun (i:Ssa.instruction) ->
      require (Hashtbl.find nodes i.cmm_path = (i.opcode,i.debug)) "operation payload/debug/path mismatch";
      Hashtbl.remove nodes i.cmm_path) instructions;
    let ch = open_out ("dumps/ssa/" ^ ir.Ssa.symbol ^ ".ssa") in
    output_string ch (Format.asprintf "%a" Ssa_printer.func ir); close_out ch) functions irs;
  let find name = List.find (fun f -> String.starts_with ~prefix:("camlExample__"^name^"_") f.Cmm.fun_name) functions in
  let trace_cmm = ref [] and trace_ssa = ref [] and calls = ref [] in
  let covered = Hashtbl.create 32 in
  let on_op trace name path = trace := (name,path,None) :: !trace in
  let on_branch trace name path taken =
    Hashtbl.replace covered (name,path,taken) ();
    trace := (name,path,Some taken) :: !trace in
  let rec cmm name args = cmm_eval ~call:cmm
      ~on_operation:(on_op trace_cmm name) ~on_branch:(on_branch trace_cmm name)
      (List.find (fun f -> f.Cmm.fun_name=name) functions) args in
  let rec ssa name args = ssa_eval
      ~call:(fun name args -> calls := name :: !calls; ssa name args)
      ~on_operation:(on_op trace_ssa name) ~on_branch:(on_branch trace_ssa name)
      (List.find (fun f -> f.Ssa.symbol=name) irs) args in
  let cases = ref [] in
  let add name args = cases := (name,args) :: !cases in
  List.iter (fun a ->
    List.iter (fun name -> add name [a]) ["negate";"constant_false";"constant_true"];
    List.iter (fun b ->
      List.iter (fun name -> add name [a;b]) ["conjunction";"disjunction";"choose";"bound"];
      List.iter (fun c -> add "nested" [a;b;c]) [0;1]) [0;1]) [0;1];
  let bounds = [0;1;-1;2;3;5;min_int;min_int+1;max_int-1;max_int] in
  let rng = Random.State.make [|4142;6|] in
  let random () = let magnitude = Random.State.full_int rng max_int in
    if Random.State.bool rng then magnitude else -magnitude in
  let integers = bounds @ List.init 1000 (fun _ -> random ()) in
  List.iter (fun x -> add "positive" [x];
    List.iter (fun a -> add "and_call" [a;x]; add "or_call" [a;x]) [0;1]) integers;
  let pairs = List.concat_map (fun x -> List.map (fun y -> x,y) bounds) bounds @
    List.init 1000 (fun _ -> let x = random () in x,random ()) in
  List.iter (fun (x,y) -> List.iter (fun name -> add name [x;y])
    ["equal";"unequal";"less";"less_equal";"greater";"greater_equal";
     "compare_and";"compare_or";"boolean_condition"]) pairs;
  let cases = List.rev !cases in
  let input = open_out "dumps/validation/inputs.txt" in
  List.iter (fun (name,args) -> let padded = Array.of_list (args @ [0;0;0]) in
    Printf.fprintf input "%s %d %d %d\n" name padded.(0) padded.(1) padded.(2)) cases;
  close_out input;
  require (Sys.command "./dumps/compiled/native < dumps/validation/inputs.txt > dumps/validation/native.txt"=0) "native failure";
  let native = open_in "dumps/validation/native.txt" in
  List.iter (fun (name,args) ->
    let expected = tag (int_of_string (input_line native)) in
    let f = find name in
    trace_cmm := []; trace_ssa := []; calls := [];
    let args_tagged = List.map tag args in
    require (cmm f.fun_name args_tagged = expected && ssa f.fun_name args_tagged = expected)
      ("native boolean mismatch: "^name);
    require (!trace_cmm = !trace_ssa) ("execution trace mismatch: "^name);
    if name = "and_call" || name = "or_call" then
      require (List.length !calls = if (List.hd args = 1) = (name = "and_call") then 1 else 0)
        "short-circuit call was executed/skipped incorrectly") cases;
  require (try ignore(input_line native); false with End_of_file -> true) "extra native output";
  close_in native;
  List.iter (fun ir -> List.iter (fun (b:Ssa.block) -> match b.terminator with
    | Condbr {cmm_path;_} -> List.iter (fun taken ->
        require (Hashtbl.mem covered (ir.Ssa.symbol,cmm_path,taken)) "unexercised boolean branch edge") [true;false]
    | _ -> ()) (Ssa.all_blocks ir)) irs;
  let f = find "negate" and dbg = Debuginfo.none in
  let c n = Cmm.Cconst_int(n,dbg) in
  let bad name body = reject name (fun () -> ignore(Cmm_to_ssa.lower {f with fun_body=body})) in
  bad "unbound exit" (Cexit(123,[]));
  bad "exit arguments" (Cexit(123,[c 1]));
  bad "recursive handler" (Ccatch(Recursive,[(123,[],c 1,dbg)],Cexit(123,[])));
  bad "unreferenced handler" (Ccatch(Nonrecursive,[(123,[],c 1,dbg)],c 3));
  bad "negative left shift" (Cop(Clsl,[c 1;c (-1)],dbg));
  bad "oversized left shift" (Cop(Clsl,[c 1;c 64],dbg));
  bad "dynamic left shift" (Cop(Clsl,[c 1; Cvar (Backend_var.With_provenance.var (fst(List.hd f.fun_args)))],dbg));
  bad "handler cannot reference itself" (Ccatch(Nonrecursive,[(123,[],Cexit(123,[]),dbg)],Cexit(123,[])));
  List.iter (fun (word,count) ->
    let body = Cmm.Cop(Clsl,[c word;c count],dbg) in
    let f = {f with Cmm.fun_body=body} in
    let ir = Cmm_to_ssa.lower f in Ssa_validate.check ir;
    let expected = Int64.shift_left (Int64.of_int word) count in
    require (ssa_eval ir [1L] = expected && cmm_eval f [1L] = expected)
      "left-shift boundary mismatch") [(-1,0);(-1,1);(1,63);(max_int,2)];
  Printf.printf "PASS: %d native/Cmm/SSA comparisons and operation/branch traces; exhaustive boolean truth tables; short-circuit call counts; complete static opcode/debug paths; both edges of every conditional; 8 rejection and 4 left-shift checks.\n" (List.length cases)
