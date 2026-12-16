exception Error of string

let lower ?(code_symbols=[]) ?(data_symbols=[]) (f : Cmm.fundecl) =
  let fail path message =
    raise (Error (Printf.sprintf "%s: %s: %s"
                    f.fun_name (Cmm_names.path path) message)) in
  let parameters = List.map (fun (binding, machine_type) ->
    if machine_type <> Cmm.typ_val && machine_type <> Cmm.typ_int then
      fail [] "unsupported parameter machine type (expected scalar val or int)";
    Ssa.{ binding; machine_type }) f.fun_args in
  let env = List.fold_left (fun env (p : Ssa.parameter) ->
    let v = Backend_var.With_provenance.var p.binding in
    if Backend_var.Map.mem v env then fail [] "duplicate parameter identity";
    Backend_var.Map.add v (Ssa.Value (Ssa.Parameter v), p.machine_type) env)
      Backend_var.Map.empty parameters in
  let builder = Ssa_builder.create f.fun_dbg in
  (* An exit terminates the current path and supplies no value. This local
     control signal propagates through operands/bindings until a CFG join. *)
  let exception No_fallthrough in
  let handlers = ref [] in
  let has_loop = ref false in
  let exception_handler = ref None in
  (* Only Clet_mut identities live here. Immutable bindings remain lexical.
     Persistent snapshots are attached to CFG edges before any scope unwinding. *)
  let mutable_values = ref Backend_var.Map.empty in
  let edge_states = Hashtbl.create 16 in
  let save_edge label = Hashtbl.replace edge_states label !mutable_values in
  let scalar ty = ty=Cmm.typ_int || ty=Cmm.typ_val in
  let merge_state path debug predecessors =
    mutable_values := Backend_var.Map.mapi (fun v _ ->
      let incoming=List.map (fun pred ->
        let state=Hashtbl.find edge_states pred in
        match Backend_var.Map.find_opt v state with
        | Some value -> pred,value
        | None -> fail path "mutable binding missing on incoming edge") predecessors in
      let first=snd(List.hd incoming) in
      if List.for_all (fun (_,value)->value=first) incoming then first
      else
        let ty=List.fold_left(fun ty (_,(_,other))->match Cmm_subset.join ty other with
          | Ok ty->ty | Error message->fail path message) (snd first) (List.tl incoming) in
        Ssa_builder.phi builder ~incoming:(List.map(fun(pred,(value,_))->pred,value) incoming)
          ~machine_type:ty ~debug ~cmm_path:path,ty) !mutable_values in
  let arm merge lower =
    try
      let value = lower () in
      let predecessor = Ssa_builder.label builder in
      save_edge predecessor;
      Ssa_builder.terminate builder (Ssa.Br merge);
      Some (predecessor, value)
    with No_fallthrough -> None in
  let join path debug merge results =
    match List.filter_map Fun.id results with
    | [] -> Ssa_builder.remove_empty builder merge; raise No_fallthrough
    | incoming ->
        Ssa_builder.switch builder merge;
        merge_state path debug (List.map fst incoming);
        let machine_type = List.fold_left (fun ty (_, (_, other)) ->
          match Cmm_subset.join ty other with
          | Ok ty -> ty | Error message -> fail path message)
          (snd (snd (List.hd incoming))) (List.tl incoming) in
        (match incoming with
         | [_, (value, _)] -> value, machine_type
         | _ -> Ssa_builder.phi builder
             ~incoming:(List.map (fun (label,(value,_)) -> label,value) incoming)
             ~machine_type ~debug ~cmm_path:path, machine_type) in
  let switch_cases path index cases dbg lower_selector lower_case =
        if Array.length index = 0 || Array.length cases = 0 then fail path "empty Cswitch";
        Array.iter (fun n -> if n < 0 || n >= Array.length cases then
          fail path "invalid Cswitch case index") index;
        Array.iteri (fun n _ -> if not (Array.mem n index) then
          fail path "unreferenced Cswitch case is unsupported") cases;
        let selector, ty = lower_selector () in
        if ty <> Cmm.typ_int then fail path "switch selector requires machine int";
        let labels = Array.map (fun (_,debug) -> Ssa_builder.new_block builder debug) cases in
        let merge = Ssa_builder.new_block builder dbg in
        Ssa_builder.terminate builder (Ssa.Switch {selector;
          targets = Array.map (Array.get labels) index; debug=dbg; cmm_path=path});
        let before = !mutable_values in
        let results = Array.mapi (fun n (body,_) ->
          mutable_values := before;
          Ssa_builder.switch builder labels.(n);
          arm merge (fun () -> lower_case (path @ [n+1]) body)) cases in
        merge,Array.to_list results in
  let catch env path id params handler dbg body lower =
        if List.mem_assoc id !handlers then fail path "duplicate static handler identity";
        let catch_scope = !mutable_values in
        let target = Ssa_builder.new_block builder dbg in
        List.iter (fun (_,ty) -> if ty <> Cmm.typ_int && ty <> Cmm.typ_val then
          fail path "static handler requires scalar int/val parameters") params;
        let incoming = ref [] in
        let outer = !handlers in
        handlers := (id,(target,params,incoming)) :: outer;
        let body_result = Fun.protect ~finally:(fun () -> handlers := outer)
          (fun () -> try Some (lower env (path @ [0]) body)
                     with No_fallthrough -> None) in
        if !incoming = [] then fail path "unreferenced static handler is unsupported";
        let merge = Ssa_builder.new_block builder dbg in
        let body_result = match body_result with
          | None -> None | Some value -> arm merge (fun () -> value) in
        (* Nonrecursive handlers see the enclosing handler environment and the
           Ccatch's lexical bindings, not bindings created inside its body. *)
        Ssa_builder.switch builder target;
        mutable_values := catch_scope;
        merge_state (path@[1]) dbg (List.map fst !incoming);
        (* Exit arguments become incoming values on the handler block. The
           declared Cmm types constrain arguments; SSA phis retain the actual
           incoming machine-type join (which may be narrower than Val). *)
        let handler_env = List.mapi (fun n (binding,_) ->
          let types = List.map (fun (_,values) -> snd (List.nth values n)) !incoming in
          let ty = List.fold_left (fun a b -> match Cmm_subset.join a b with
            | Ok ty -> ty | Error message -> fail path message) (List.hd types) (List.tl types) in
          let edges = List.rev_map (fun (label,values) -> label,fst (List.nth values n)) !incoming in
          let value = match edges with
            | [_,value] -> value
            | _ -> Ssa_builder.phi builder ~incoming:edges ~machine_type:ty
                ~debug:dbg ~cmm_path:(path@[1]) in
          Backend_var.With_provenance.var binding,(value,ty)) params
          |> List.fold_left (fun env (v,value) ->
               if Backend_var.Map.mem v env || Backend_var.Map.mem v !mutable_values then fail path "duplicate static parameter identity";
               Backend_var.Map.add v value env) env in
        let handler_result = arm merge (fun () -> lower handler_env (path @ [1]) handler) in
        merge, [body_result; handler_result]
  in
  (* Handler entry must receive the state at the throw, not the state at try
     entry or the normal fallthrough. Keep the lexical scope separately, then
     merge snapshots attached to the actual exceptional predecessors. Restoring
     the outer handler before translating this handler prevents self-catching. *)
  let try_body env path binding dbg body handler lower =
    let scope = !mutable_values in
    let target = Ssa_builder.new_block builder dbg in
    let incoming = ref [] in
    let outer = !exception_handler in
    exception_handler := Some(target,incoming);
    let body_result=Fun.protect ~finally:(fun()->exception_handler:=outer)
      (fun()->try Some(lower env (path@[0]) body) with No_fallthrough->None) in
    if !incoming=[] then fail path "Ctrywith has no modeled exceptional edge";
    let merge=Ssa_builder.new_block builder dbg in
    let body_result=match body_result with None->None | Some value->arm merge(fun()->value) in
    Ssa_builder.switch builder target;
    mutable_values:=scope;
    let edges=List.rev !incoming in
    merge_state (path@[1]) dbg (List.map fst edges);
    let ty=List.fold_left(fun ty (_,(_,other))->match Cmm_subset.join ty other with
      | Ok ty->ty | Error message->fail path message) (snd(snd(List.hd edges))) (List.tl edges) in
    let value=match edges with
      | [_,(value,_)] -> value
      | _ -> Ssa_builder.phi builder ~incoming:(List.map(fun(label,(value,_))->label,value) edges)
          ~machine_type:ty ~debug:dbg ~cmm_path:(path@[1]) in
    let v=Backend_var.With_provenance.var binding in
    if Backend_var.Map.mem v env || Backend_var.Map.mem v !mutable_values then fail path "duplicate exception binding";
    let env=Backend_var.Map.add v (value,ty) env in
    let handler_result=arm merge(fun()->lower env (path@[1]) handler) in
    merge,[body_result;handler_result]
  in
  (* Exceptional calls have private normal/exception bridge blocks. Their
     outcome values are defined only at the corresponding bridge entry. *)
  let invoke path dbg opcode operands machine_type =
    let target,incoming=Option.get !exception_handler in
    let result=if machine_type=Cmm.typ_void then None else Some(Ssa_builder.fresh builder) in
    let exception_result=Ssa_builder.fresh builder in
    let normal=Ssa_builder.new_block builder dbg in
    let exceptional=Ssa_builder.new_block builder dbg in
    let call=Ssa.{result;opcode;operands;machine_type;debug=dbg;cmm_path=path} in
    Ssa_builder.terminate builder (Ssa.Invoke{call;normal;exceptional;exception_result});
    Ssa_builder.switch builder exceptional;
    save_edge exceptional;
    incoming:=(exceptional,(Ssa.Value(Temporary exception_result),Cmm.typ_val)):: !incoming;
    Ssa_builder.terminate builder (Ssa.Br target);
    Ssa_builder.switch builder normal;
    Option.map(fun id->Ssa.Value(Ssa.Temporary id)) result
  in
  let mutable_binding env path binding ty lower_definition body =
    let v=Backend_var.With_provenance.var binding in
    if not(scalar ty) then fail path "mutable local requires scalar int/val machine type";
    if Backend_var.Map.mem v env || Backend_var.Map.mem v !mutable_values then
      fail path "duplicate mutable binding identity";
    let value=lower_definition () in
    if not(scalar(snd value)) then fail path "mutable initializer requires scalar int/val";
    (* A declared Int local may be initialized from a Val parameter in real Cmm.
       Retain actual SSA operand types; joining Int/Val uses Cmm.lub_component. *)
    mutable_values := Backend_var.Map.add v value !mutable_values;
    Fun.protect ~finally:(fun()->mutable_values := Backend_var.Map.remove v !mutable_values) body in
  let rec expression env path = function
    | Cmm.Cconst_symbol(name,dbg) when List.mem name code_symbols -> Ssa.Symbol(name,dbg),Cmm.typ_int
    | Cmm.Cconst_symbol(name,dbg) when List.mem name data_symbols -> Ssa.Data_symbol(name,dbg),Cmm.typ_int
    | Ctrywith(body,binding,handler,dbg) ->
        let merge,results=try_body env path binding dbg body handler expression in
        join path dbg merge results
    | Cop ((Craise _ as opcode),[arg],dbg) ->
        let value,ty=expression env (path@[0]) arg in
        if not(scalar ty) then fail path "raise requires scalar exception value";
        let target=Option.map(fun(target,incoming)->
          let pred=Ssa_builder.label builder in save_edge pred;
          incoming:=(pred,(value,ty)):: !incoming; target) !exception_handler in
        Ssa_builder.terminate builder (Ssa.Raise{opcode;exception_value=value;target;debug=dbg;cmm_path=path});
        raise No_fallthrough
    | Cmm.Cconst_natint (n,dbg) -> Ssa.Native_constant(n,dbg), Cmm.typ_int
    | Cmm.Cconst_int (n, dbg) -> Ssa.Constant (n, dbg), Cmm.typ_int
    | Cvar v -> (match Backend_var.Map.find_opt v !mutable_values with
        | Some value -> value
        | None -> match Backend_var.Map.find_opt v env with
        | Some operand -> operand
        | None -> fail path ("unbound Cvar " ^ Backend_var.unique_name v))
    | Clet_mut (binding, ty, definition, body) ->
        mutable_binding env path binding ty (fun () -> expression env (path@[0]) definition) (fun () -> expression env (path@[1]) body)
    | Cassign _ -> fail path "Cassign has no scalar result; expected effect context"
    | Clet (binding, definition, body) ->
        let body_env = bind env path binding definition in
        expression body_env (path @ [1]) body
    | Csequence (first, second) ->
        discard env (path @ [0]) first;
        expression env (path @ [1]) second
    | Cifthenelse (condition, then_dbg, ifso, else_dbg, ifnot, dbg) ->
        let merge, else_block = branch env path condition then_dbg else_dbg dbg in
        let before = !mutable_values in
        let then_result = arm merge (fun () -> expression env (path @ [1]) ifso) in
        mutable_values := before;
        Ssa_builder.switch builder else_block;
        let else_result = arm merge (fun () -> expression env (path @ [2]) ifnot) in
        join path dbg merge [then_result; else_result]
    | Cswitch (selector, index, cases, dbg) ->
        let merge,results = switch_cases path index cases dbg (fun () -> expression env (path@[0]) selector)
          (fun path body -> expression env path body) in
        join path dbg merge results
    | Ccatch (_, [], body) -> expression env (path @ [0]) body
    | Ccatch (Nonrecursive, [(id, params, handler, dbg)], body) ->
        let merge,results=catch env path id params handler dbg body expression in
        join path dbg merge results
    | Ccatch _ -> fail path "unsupported Ccatch shape or result context"
    | Cexit (id, args) ->
        (match List.assoc_opt id !handlers with
         | None -> fail path "unbound or recursive static exit"
         | Some (target,params,incoming) ->
             if List.length args <> List.length params then fail path "static exit arity mismatch";
             let values=Cmm_arguments.lower(fun n arg->expression env (path@[n]) arg) args in
             List.iter2 (fun (_,expected) (_,actual) ->
               if actual <> expected && not (expected=Cmm.typ_val && actual=Cmm.typ_int)
               then fail path "static exit machine type mismatch") params values;
             save_edge (Ssa_builder.label builder);
             incoming := (Ssa_builder.label builder,values) :: !incoming;
             Ssa_builder.terminate builder (Ssa.Br target);
             raise No_fallthrough)
    | Cop (Ccheckbound, _, _) -> fail path "Ccheckbound requires effect context"
    | Cop (Cstore _, _, _) -> fail path "Cstore has no scalar result; expected effect context"
    | Cop (Capply ty, _, _) when ty=Cmm.typ_void -> fail path "void Capply has no scalar result; expected effect context"
    | Cop (Capply _, _, _) as call -> lower_operation env path call
    | Cop (opcode, _, _) as op when Cmm_subset.is_supported opcode ->
        lower_operation env path op
    | Cop (op, _, _) -> fail path ("unsupported operation " ^ Cmm_names.operation op)
    | expr -> fail path ("unsupported expression " ^ Cmm_names.expression expr)
  and lower_operation env path = function
    | Cmm.Cop (opcode, args, dbg) when Cmm_subset.is_supported opcode ->
        let operands = Cmm_arguments.lower (fun index arg ->
          match opcode,index,arg with
          | Cmm.Capply _,0,Cmm.Cconst_symbol(name,dbg)->Ssa.Symbol(name,dbg)
          | _->fst(expression env (path@[index]) arg)) args in
        let machine_type = match Cmm_subset.check_operands opcode operands with
          | Ok ty -> ty | Error message -> fail path message in
        let operand = match opcode,!exception_handler with
          | Cmm.Capply _,Some _ -> Option.get(invoke path dbg opcode operands machine_type)
          | _ -> Ssa_builder.emit builder ~opcode ~operands ~machine_type ~debug:dbg ~cmm_path:path in
        operand, machine_type
    | Cop (op, _, _) -> fail path ("unsupported operation " ^ Cmm_names.operation op)
    | expr -> fail path ("unsupported expression " ^ Cmm_names.expression expr)
  and branch env path condition then_dbg else_dbg dbg =
    (* Lower the condition first: it may itself end in a newly created merge.
       Both arms inherit the same lexical environment. *)
    let condition, ty = expression env (path @ [0]) condition in
    if ty <> Cmm.typ_int then fail path "condition requires machine type int";
    let ifso = Ssa_builder.new_block builder then_dbg in
    let ifnot = Ssa_builder.new_block builder else_dbg in
    let merge = Ssa_builder.new_block builder dbg in
    Ssa_builder.terminate builder (Ssa.Condbr {condition; ifso; ifnot;
      debug = dbg; cmm_path = path});
    Ssa_builder.switch builder ifso;
    merge, ifnot
  and bind env path binding definition =
    let v = Backend_var.With_provenance.var binding in
    if Backend_var.Map.mem v env || Backend_var.Map.mem v !mutable_values then fail path "duplicate local binding identity";
    (* The definition sees the enclosing environment; the body receives a
       persistent extension. Child 0 = definition, child 1 = body. *)
    let value = expression env (path @ [0]) definition in
    Backend_var.Map.add v value env
  and discard env path = function
    | Cmm.Ctrywith(body,binding,handler,dbg) ->
        let merge,results=try_body env path binding dbg body handler discard in
        let predecessors=List.filter_map(Option.map fst) results in
        if predecessors=[] then begin Ssa_builder.remove_empty builder merge; raise No_fallthrough end;
        Ssa_builder.switch builder merge; merge_state path dbg predecessors
    | Cmm.Ccatch (Recursive,[(id,[],body,dbg)],Cexit(start,[])) when id=start ->
        (* The pinned compiler enters a while/for handler with a static exit.
           Its outer nonrecursive handler already collects the loop exits. *)
        if List.mem_assoc id !handlers then fail path "duplicate loop identity";
        has_loop:=true;
        let header=Ssa_builder.new_block builder dbg in
        let first=Ssa_builder.label builder in
        save_edge first;
        Ssa_builder.terminate builder (Br header);
        Ssa_builder.switch builder header;
        let pending=Backend_var.Map.mapi (fun _ (_,ty) ->
          Ssa_builder.fresh builder,ty) !mutable_values in
        mutable_values:=Backend_var.Map.map (fun (n,ty)->Ssa.Value(Temporary n),ty) pending;
        let incoming=ref [] and outer= !handlers in
        handlers:=(id,(header,[],incoming))::outer;
        let falls_through=Fun.protect ~finally:(fun ()->handlers:=outer)
          (fun ()->try discard env (path@[1]) body; true with No_fallthrough->false) in
        let preds=first::List.rev_map fst !incoming in
        let phis=Backend_var.Map.bindings pending |> List.map (fun (v,(result,machine_type))->
          let incoming=List.map (fun pred ->
            pred,fst(Backend_var.Map.find v (Hashtbl.find edge_states pred))) preds in
          Ssa.{result;machine_type;incoming;debug=dbg;cmm_path=path@[1]}) in
        Ssa_builder.complete_header builder header phis;
        if not falls_through then raise No_fallthrough
    | Cmm.Ccatch (_,[],body) -> discard env (path@[0]) body
    | Ccatch (Nonrecursive,[(id,params,handler,dbg)],body) ->
        let merge,results=catch env path id params handler dbg body discard in
        let predecessors=List.filter_map (Option.map fst) results in
        if predecessors=[] then begin Ssa_builder.remove_empty builder merge; raise No_fallthrough end;
        Ssa_builder.switch builder merge;
        merge_state path dbg predecessors
    | Cmm.Cswitch(selector,index,cases,dbg) ->
        let merge,results=switch_cases path index cases dbg (fun () -> expression env (path@[0]) selector)
          (fun path body -> discard env path body) in
        let predecessors=List.filter_map (Option.map fst) results in
        if predecessors=[] then begin Ssa_builder.remove_empty builder merge; raise No_fallthrough end;
        Ssa_builder.switch builder merge;
        merge_state path dbg predecessors
    | Cmm.Clet_mut (binding,ty,definition,body) ->
        mutable_binding env path binding ty (fun () -> expression env (path@[0]) definition) (fun () -> discard env (path@[1]) body)
    | Cassign (v,rhs) ->
        if not(Backend_var.Map.mem v !mutable_values) then fail path "assignment requires an in-scope mutable binding";
        let value=expression env (path@[0]) rhs in
        if not(scalar(snd value)) then fail path "mutable assignment requires scalar int/val";
        mutable_values := Backend_var.Map.add v value !mutable_values
    (* Empty Ctuple is a zero-component machine value, not a heap tuple.
       It is accepted only when discarded; no fictitious word is emitted. *)
    | Cmm.Cop (opcode, args, dbg) when (match opcode with
        | Ccheckbound | Cstore _ -> true | Capply ty -> ty=Cmm.typ_void | _ -> false) ->
        let operands=Cmm_arguments.lower (fun n arg -> match opcode,n,arg with
          | Cmm.Capply _,0,Cmm.Cconst_symbol(name,dbg)->Ssa.Symbol(name,dbg)
          | _->fst(expression env (path@[n]) arg)) args in
        (match Cmm_subset.check_operands opcode operands with
         | Ok ty when ty=Cmm.typ_void ->
             (match opcode,!exception_handler with
              | (Cmm.Capply _ | Ccheckbound),Some _ -> ignore(invoke path dbg opcode operands ty)
              | _ -> Ssa_builder.emit_effect builder ~opcode ~operands ~debug:dbg ~cmm_path:path)
         | Ok _ -> fail path "expected void effect"
         | Error message -> fail path message)
    | Cmm.Ctuple [] -> ()
    | Cifthenelse (condition, then_dbg, ifso, else_dbg, ifnot, dbg) ->
        let merge, else_block = branch env path condition then_dbg else_dbg dbg in
        let before = !mutable_values in
        let then_result = arm merge (fun () -> discard env (path @ [1]) ifso) in
        mutable_values := before;
        Ssa_builder.switch builder else_block;
        let else_result = arm merge (fun () -> discard env (path @ [2]) ifnot) in
        if then_result = None && else_result = None then begin
          Ssa_builder.remove_empty builder merge; raise No_fallthrough
        end;
        Ssa_builder.switch builder merge;
        merge_state path dbg (List.filter_map (Option.map fst) [then_result;else_result])
    | Csequence (first, second) ->
        discard env (path @ [0]) first;
        discard env (path @ [1]) second
    | Clet (binding, definition, body) ->
        let body_env = bind env path binding definition in
        discard body_env (path @ [1]) body
    | expr -> ignore (expression env path expr)
  in
  let result = try Some(expression env [] f.fun_body) with No_fallthrough -> None in
  let result_type,entry,blocks=match result with
    | None -> let entry,blocks=Ssa_builder.finish_closed builder in Cmm.typ_void,entry,blocks
    | Some(operand,ty) ->
        if ty=Cmm.typ_addr then fail [] "returning derived heap addresses is unsupported";
        let entry,blocks=Ssa_builder.finish builder operand in ty,entry,blocks in
  let ir=Ssa.{ symbol = f.fun_name; parameters; result_type;
        entry; blocks; debug = f.fun_dbg } in
  if !has_loop then Ssa_builder.resolve_loop_types ir else ir
