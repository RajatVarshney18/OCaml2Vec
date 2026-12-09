open Ocaml2vec

let require condition message = if not condition then failwith message
let reject label f =
  let rejected = try f (); false with
    | Cmm_to_ssa.Error _ | Ssa_validate.Error _ -> true in
  require rejected ("expected diagnostic: " ^ label)

let read_file filename =
  let channel = open_in_bin filename in
  Fun.protect ~finally:(fun () -> close_in channel) (fun () ->
    really_input_string channel (in_channel_length channel))

(* Int64 models the full 64-bit machine word, including the extra bit that an
   OCaml int cannot hold. Addition wraps modulo 2^64. *)
let tag n = Int64.logor (Int64.shift_left (Int64.of_int n) 1) 1L
let untag n = Int64.to_int (Int64.shift_right n 1)

(* Traces contain executed Cop source paths and selected Cifthenelse edges.
   They detect accidental speculation, omission and evaluation-order changes. *)
exception Static_exit of int * int64 list

let cmm_eval ?(memory = fun _ _ -> failwith "no Cmm memory model") ?(call = fun _ _ -> failwith "unresolved Cmm call") ?(on_operation = fun _ -> ()) ?(on_branch = fun _ _ -> ())
    (f : Cmm.fundecl) values =
  let env = List.fold_left2 (fun env (v, _) n ->
    Backend_var.Map.add (Backend_var.With_provenance.var v) n env)
      Backend_var.Map.empty f.fun_args values in
  let locals = ref Backend_var.Map.empty in
  let rec eval env path = function
    | Cmm.Ccatch (Nonrecursive, [(id, params, handler, _)], body) ->
        (try eval env (path @ [0]) body with Static_exit (target, values) when target = id ->
          let env=List.fold_left2 (fun env (binding,_) value ->
            Backend_var.Map.add (Backend_var.With_provenance.var binding) value env) env params values in
          eval env (path @ [1]) handler)
    | Ccatch (_, [], body) -> eval env (path @ [0]) body
    | Cexit (id, args) ->
        let rec arguments n = function
          | [] -> []
          | arg::rest -> let rest=arguments (n+1) rest in
              let value=eval env (path@[n]) arg in value::rest in
        raise (Static_exit (id, arguments 0 args))
    | Cmm.Cconst_natint (n,_) -> Int64.of_nativeint n
    | Cmm.Cconst_int (n, _) -> Int64.of_int n
    | Cvar v -> (match Backend_var.Map.find_opt v !locals with Some cell -> !cell | None -> Backend_var.Map.find v env)
    | Clet_mut (binding,_,definition,body) ->
        let value=eval env (path@[0]) definition in
        let v=Backend_var.With_provenance.var binding in
        locals := Backend_var.Map.add v (ref value) !locals;
        Fun.protect ~finally:(fun()->locals:=Backend_var.Map.remove v !locals)
          (fun()->eval env (path@[1]) body)
    | Clet (binding, definition, body) ->
        let value = eval env (path @ [0]) definition in
        let v = Backend_var.With_provenance.var binding in
        eval (Backend_var.Map.add v value env) (path @ [1]) body
    | Csequence (first, second) ->
        discard env (path @ [0]) first; eval env (path @ [1]) second
    | Cswitch (selector,index,cases,_) ->
        let word = eval env (path @ [0]) selector in
        if word < 0L || word >= Int64.of_int (Array.length index) then
          failwith "Cmm switch selector outside table";
        let n=index.(Int64.to_int word) in
        eval env (path @ [n+1]) (fst cases.(n))
    | Cifthenelse (condition, _, ifso, _, ifnot, _) ->
        let taken = eval env (path @ [0]) condition <> 0L in
        on_branch path taken;
        if taken then eval env (path @ [1]) ifso else eval env (path @ [2]) ifnot
    | Cop (Capply _, Cconst_symbol (name,_) :: args, _) ->
        let rec arguments index = function
          | [] -> []
          | a::rest -> let rest = arguments (index+1) rest in
              let a = eval env (path @ [index]) a in a::rest in
        let args = arguments 1 args in
        let value = call name args in on_operation path; value
    | Cop ((Calloc | Cadda | Cload _) as op, args, _) ->
        let rec arguments index = function
          | [] -> []
          | a::rest -> let rest = arguments (index+1) rest in
              let a = eval env (path @ [index]) a in a::rest in
        let args = arguments 0 args in
        let result = memory op args in on_operation path; result
    | Cop (op, [a; b], _) ->
        let b = eval env (path @ [1]) b in
        let a = eval env (path @ [0]) a in
        let result = match op with
          | Cand -> Int64.logand a b
          | Caddi -> Int64.add a b | Csubi -> Int64.sub a b | Cmuli -> Int64.mul a b
          | Clsl when b >= 0L && b < 64L -> Int64.shift_left a (Int64.to_int b)
          | Casr when b >= 0L && b < 64L -> Int64.shift_right a (Int64.to_int b)
          | Ccmpa comparison ->
              let cmp=Int64.unsigned_compare a b in
              let truth=match comparison with
                | Ceq -> cmp=0 | Cne -> cmp<>0 | Clt -> cmp<0
                | Cle -> cmp<=0 | Cgt -> cmp>0 | Cge -> cmp>=0 in
              if truth then 1L else 0L
          | Ccmpi comparison ->
              let result = match comparison with
                | Ceq -> a = b | Cne -> a <> b | Clt -> a < b
                | Cgt -> a > b | Cle -> a <= b | Cge -> a >= b in
              if result then 1L else 0L
          | _ -> failwith "test Cmm evaluator: unsupported operation" in
        on_operation path; result
    | _ -> failwith "test Cmm evaluator: unsupported constructor"
  and discard env path = function
    | Cmm.Cswitch(selector,index,cases,_) ->
        let word=eval env (path@[0]) selector in
        require(word>=0L && word<Int64.of_int(Array.length index)) "discarded switch selector outside table";
        let n=index.(Int64.to_int word) in discard env (path@[n+1]) (fst cases.(n))
    | Cmm.Cassign(v,rhs) -> let value=eval env (path@[0]) rhs in
        (Backend_var.Map.find v !locals) := value
    | Clet_mut(binding,_,definition,body) ->
        let value=eval env (path@[0]) definition in
        let v=Backend_var.With_provenance.var binding in
        locals := Backend_var.Map.add v (ref value) !locals;
        Fun.protect ~finally:(fun()->locals:=Backend_var.Map.remove v !locals)
          (fun()->discard env (path@[1]) body)
    | Cmm.Cop ((Cstore _ as op), [address;value], _) ->
        let value=eval env (path@[1]) value in
        let address=eval env (path@[0]) address in
        ignore(memory op [address;value]); on_operation path
    | Cmm.Ctuple [] -> ()
    | Csequence (first, second) ->
        discard env (path @ [0]) first; discard env (path @ [1]) second
    | Clet (binding, definition, body) ->
        let value = eval env (path @ [0]) definition in
        discard (Backend_var.Map.add (Backend_var.With_provenance.var binding) value env)
          (path @ [1]) body
    | Cifthenelse (condition, _, ifso, _, ifnot, _) ->
        let taken = eval env (path @ [0]) condition <> 0L in
        on_branch path taken;
        if taken then discard env (path @ [1]) ifso else discard env (path @ [2]) ifnot
    | expr -> ignore (eval env path expr) in
  eval env [] f.fun_body

let ssa_eval ?(memory = fun _ _ -> failwith "no SSA memory model") ?(call = fun _ _ -> failwith "unresolved SSA call") ?(on_operation = fun _ -> ()) ?(on_branch = fun _ _ -> ())
    (f : Ssa.func) values =
  let params = List.fold_left2 (fun env (p : Ssa.parameter) n ->
    Backend_var.Map.add (Backend_var.With_provenance.var p.binding) n env)
      Backend_var.Map.empty f.parameters values in
  let temps = Hashtbl.create 8 in
  let operand = function
    | Ssa.Symbol _ -> failwith "symbol used as word"
    | Ssa.Native_constant (n,_) -> Int64.of_nativeint n
    | Ssa.Constant (n, _) -> Int64.of_int n
    | Value (Parameter v) -> Backend_var.Map.find v params
    | Value (Temporary n) -> Hashtbl.find temps n in
  let rec execute steps predecessor (block : Ssa.block) =
    require (steps < 1000) "SSA interpreter exceeded block limit";
    (* Phi reads happen simultaneously on entry, from the actual incoming edge. *)
    let phi_values = List.map (fun (p : Ssa.phi) ->
      p.result, operand (List.assoc predecessor p.incoming)) block.phis in
    List.iter (fun (id, value) -> Hashtbl.replace temps id value) phi_values;
    List.iter (fun (i : Ssa.instruction) ->
      let result = match i.opcode, i.operands with
        | (Cmm.Calloc | Cadda | Cload _ | Cstore _) as op, args -> memory op (List.map operand args)
        | Cmm.Capply _, Symbol (name,_) :: args -> call name (List.map operand args)
        | Cmm.Cand, [a; b] -> Int64.logand (operand a) (operand b)
        | Cmm.Csubi, [a; b] -> Int64.sub (operand a) (operand b)
        | Cmm.Clsl, [a; Constant (count, _)] when count >= 0 && count < 64 ->
            Int64.shift_left (operand a) count
        | Cmm.Caddi, [a; b] -> Int64.add (operand a) (operand b)
        | Cmm.Cmuli, [a; b] -> Int64.mul (operand a) (operand b)
        | Cmm.Casr, [a; Constant (count, _)] when count >= 0 && count < 64 ->
            Int64.shift_right (operand a) count
        | (Cmm.Ccmpi predicate | Ccmpa predicate), [a; b] ->
            let cmp = (match i.opcode with Cmm.Ccmpa _ -> Int64.unsigned_compare | _ -> Int64.compare) (operand a) (operand b) in
            let truth = match predicate with
              | Ceq -> cmp = 0 | Cne -> cmp <> 0 | Clt -> cmp < 0
              | Cgt -> cmp > 0 | Cle -> cmp <= 0 | Cge -> cmp >= 0 in
            if truth then 1L else 0L
        | _ -> failwith "test SSA evaluator: unsupported opcode" in
      Option.iter (fun id -> Hashtbl.replace temps id result) i.result;
      on_operation i.cmm_path) block.instructions;
    let goto target = execute (steps + 1) block.label
        (List.find (fun (b : Ssa.block) -> b.label = target) (Ssa.all_blocks f)) in
    match block.terminator with
    | Ret result -> operand result
    | Br target -> goto target
    | Switch {selector;targets;_} ->
        let word=operand selector in
        require (word >= 0L && word < Int64.of_int (Array.length targets)) "SSA switch selector outside table";
        goto targets.(Int64.to_int word)
    | Condbr {condition; ifso; ifnot; cmm_path; _} ->
        let taken = operand condition <> 0L in
        on_branch cmm_path taken;
        goto (if taken then ifso else ifnot) in
  execute 0 (-1) f.entry
