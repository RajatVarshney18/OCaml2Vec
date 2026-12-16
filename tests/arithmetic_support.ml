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
exception Raised of int64
(* A stable test handle for the bounds exception. The runtime message is opaque. *)
let bounds_exception = 16777344L
exception Static_exit of int * int64 list

let cmm_eval ?(indirect = fun _ _ -> failwith "unresolved indirect Cmm call") ?(symbol = fun _ -> failwith "unresolved data symbol") ?(memory = fun _ _ -> failwith "no Cmm memory model") ?(call = fun _ _ -> failwith "unresolved Cmm call") ?(on_operation = fun _ -> ()) ?(on_branch = fun _ _ -> ())
    (f : Cmm.fundecl) values =
  let env = List.fold_left2 (fun env (v, _) n ->
    Backend_var.Map.add (Backend_var.With_provenance.var v) n env)
      Backend_var.Map.empty f.fun_args values in
  let locals = ref Backend_var.Map.empty in
  let rec eval env path = function
    | Cmm.Cconst_symbol(name,_) -> symbol name
    | Ctrywith(body,binding,handler,_) ->
        (try eval env (path@[0]) body with Raised exn ->
          eval (Backend_var.Map.add (Backend_var.With_provenance.var binding) exn env) (path@[1]) handler)
    | Cop(Craise _,[arg],_) -> let value=eval env (path@[0]) arg in
        on_operation path; raise(Raised value)
    | Cmm.Ccatch (Nonrecursive, [(id, params, handler, _)], body) ->
        (try eval env (path @ [0]) body with Static_exit (target, values) when target = id ->
          let env=List.fold_left2 (fun env (binding,_) value ->
            Backend_var.Map.add (Backend_var.With_provenance.var binding) value env) env params values in
          eval env (path @ [1]) handler)
    | Ccatch (_, [], body) -> eval env (path @ [0]) body
    | Cexit (id, args) ->
        raise (Static_exit (id, Cmm_arguments.lower(fun n arg->eval env (path@[n]) arg) args))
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
        let args=Cmm_arguments.lower(fun n arg->eval env (path@[n+1]) arg) args in
        Fun.protect ~finally:(fun()->on_operation path) (fun()->call name args)
    | Cop (Capply _, target::args, _) ->
        let words=Cmm_arguments.lower(fun n arg->eval env (path@[n]) arg) (target::args) in
        Fun.protect ~finally:(fun()->on_operation path)
          (fun()->indirect (List.hd words) (List.tl words))
    | Cop ((Calloc | Cadda | Cload _) as op, args, _) ->
        let args=Cmm_arguments.lower(fun n arg->eval env (path@[n]) arg) args in
        let result = memory op args in on_operation path; result
    | Cop (op, [a; b], _) ->
        let args=Cmm_arguments.lower(fun n arg->eval env (path@[n]) arg) [a;b] in
        let a=List.hd args and b=List.nth args 1 in
        let result = match op with
          | Clsr when b>=0L && b<64L -> Int64.shift_right_logical a (Int64.to_int b)
          | Cor -> Int64.logor a b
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
    | Cmm.Ctrywith(body,binding,handler,_) ->
        (try discard env (path@[0]) body with Raised exn ->
          discard (Backend_var.Map.add (Backend_var.With_provenance.var binding) exn env) (path@[1]) handler)
    | Cmm.Ccatch (Recursive,[(id,[],body,_)],Cexit(start,[])) when id=start ->
        let rec repeat n =
          require (n < 1000) "Cmm test loop exceeded iteration budget";
          try discard env (path@[1]) body with
          | Static_exit(target,[]) when target=id -> repeat (n+1) in
        repeat 0
    | Cmm.Ccatch (_,[],body) -> discard env (path@[0]) body
    | Ccatch (Nonrecursive,[(id,params,handler,_)],body) ->
        (try discard env (path@[0]) body with Static_exit(target,values) when target=id ->
          let env=List.fold_left2(fun env (binding,_) value ->
            Backend_var.Map.add (Backend_var.With_provenance.var binding) value env) env params values in
          discard env (path@[1]) handler)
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
    | Cmm.Cop(Ccheckbound,[bound;index],_) ->
        let args=Cmm_arguments.lower(fun n arg->eval env (path@[n]) arg) [bound;index] in
        on_operation path;
        if Int64.unsigned_compare (List.nth args 1) (List.hd args) >= 0 then
          raise (Raised bounds_exception)
    | Cmm.Cop ((Cstore _ as op), [address;value], _) ->
        let args=Cmm_arguments.lower(fun n arg->eval env (path@[n]) arg) [address;value] in
        let address=List.hd args and value=List.nth args 1 in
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

let ssa_eval ?(indirect = fun _ _ -> failwith "unresolved indirect SSA call") ?(symbol = fun _ -> failwith "unresolved data symbol") ?(memory = fun _ _ -> failwith "no SSA memory model") ?(call = fun _ _ -> failwith "unresolved SSA call") ?(on_operation = fun _ -> ()) ?(on_branch = fun _ _ -> ())
    (f : Ssa.func) values =
  let params = List.fold_left2 (fun env (p : Ssa.parameter) n ->
    Backend_var.Map.add (Backend_var.With_provenance.var p.binding) n env)
      Backend_var.Map.empty f.parameters values in
  let temps = Hashtbl.create 8 in
  let operand = function
    | Ssa.Data_symbol(name,_) -> symbol name
    | Ssa.Symbol(name,_) -> symbol name
    | Ssa.Native_constant (n,_) -> Int64.of_nativeint n
    | Ssa.Constant (n, _) -> Int64.of_int n
    | Value (Parameter v) -> Backend_var.Map.find v params
    | Value (Temporary n) -> Hashtbl.find temps n in
  let check_bound args = match List.map operand args with
    | [bound;index] when Int64.unsigned_compare index bound < 0 -> 0L
    | [_;_] -> raise (Raised bounds_exception)
    | _ -> failwith "malformed bounds check" in
  let rec execute steps predecessor (block : Ssa.block) =
    require (steps < 1000) "SSA interpreter exceeded block limit";
    (* Phi reads happen simultaneously on entry, from the actual incoming edge. *)
    let phi_values = List.map (fun (p : Ssa.phi) ->
      p.result, operand (List.assoc predecessor p.incoming)) block.phis in
    List.iter (fun (id, value) -> Hashtbl.replace temps id value) phi_values;
    List.iter (fun (i : Ssa.instruction) ->
      let result = match i.opcode, i.operands with
        | (Cmm.Calloc | Cadda | Cload _ | Cstore _) as op, args -> memory op (List.map operand args)
        | Cmm.Capply _, Symbol (name,_) :: args ->
            (try call name (List.map operand args) with Raised _ as exn -> on_operation i.cmm_path; raise exn)
        | Cmm.Capply _, target::args ->
            (try indirect (operand target) (List.map operand args)
             with Raised _ as exn -> on_operation i.cmm_path; raise exn)
        | Cmm.Ccheckbound,args ->
            (try check_bound args with Raised _ as exn -> on_operation i.cmm_path; raise exn)
        | Cmm.Clsr,[a;Constant(n,_)] -> Int64.shift_right_logical (operand a) n
        | Cmm.Cor,[a;b] -> Int64.logor (operand a) (operand b)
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
    | Raise {exception_value;target;cmm_path;_} ->
        let exn=operand exception_value in on_operation cmm_path;
        (match target with Some target->goto target | None->raise(Raised exn))
    | Invoke {call=i;normal;exceptional;exception_result} ->
        let outcome=try
          let value=if i.opcode=Cmm.Ccheckbound then check_bound i.operands else match i.operands with
            | Symbol(name,_)::args -> call name (List.map operand args)
            | target::args -> indirect (operand target) (List.map operand args)
            | [] -> failwith "invalid exceptional call" in Ok value
          with Raised exn -> Error exn in
        on_operation i.cmm_path;
        (match outcome with
         | Ok value -> Option.iter(fun id->Hashtbl.replace temps id value) i.result; goto normal
         | Error exn -> Hashtbl.replace temps exception_result exn; goto exceptional)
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
