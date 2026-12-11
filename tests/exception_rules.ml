open Ocaml2vec
open Arithmetic_support
let check (f:Cmm.fundecl) =
  let d=Debuginfo.none in
  let exn=Backend_var.With_provenance.create(Backend_var.create_local "exn") in
  List.iter(fun kind->
    let body=Cmm.Ctrywith(Cop(Craise kind,[Cconst_int(7,d)],d),exn,
      Cvar(Backend_var.With_provenance.var exn),d) in
    let fixture={f with fun_body=body} in
    let ir=Cmm_to_ssa.lower fixture in Ssa_validate.check ir;
    require(cmm_eval fixture [1L;3L]=ssa_eval ir [1L;3L]) "raise kind evaluation";
    require(List.exists(fun(b:Ssa.block)->match b.terminator with
      | Raise {opcode=Craise k;_}->k=kind | _->false)(Ssa.all_blocks ir)) "raise kind lost")
    [Lambda.Raise_regular;Raise_reraise;Raise_notrace];
  let c n=Cmm.Cconst_int(n,d) in
  let call=Cmm.Cop(Capply Cmm.typ_val,[Cconst_symbol("test_call",d);c 1],d) in
  let fixture={f with fun_body=Ctrywith(call,exn,c 9,d)} in
  let ir=Cmm_to_ssa.lower fixture in Ssa_validate.check ir;
  let normal,exceptional,result,exception_result = match ir.entry.terminator with
    | Invoke {normal;exceptional;call={result=Some result;_};exception_result}->normal,exceptional,result,exception_result
    | _->failwith "expected exceptional call" in
  (* Keep the original CFG reachable so each check specifically exercises
     edge-scoped dominance, rather than failing first on an orphaned handler. *)
  let use_on label result = {ir with blocks=List.map(fun(b:Ssa.block)->
    if b.label=label then
      let instruction=Ssa.{result=Some 1000;opcode=Cmm.Caddi;
        operands=[Value(Temporary result);Constant(0,d)];machine_type=Cmm.typ_int;
        debug=d;cmm_path=[]} in
      {b with instructions=instruction::b.instructions} else b) ir.blocks} in
  let reject_dominance name candidate =
    let message=try Ssa_validate.check candidate; failwith(name^": accepted")
      with Ssa_validate.Error message->message in
    require(message="temporary definition does not dominate use") name in
  reject_dominance "exception unavailable on normal path" (use_on normal exception_result);
  reject_dominance "call result unavailable on exceptional path" (use_on exceptional result);
  reject "outcomes cannot share a bridge" (fun()->
    let terminator=match ir.entry.terminator with
      | Invoke i->Ssa.Invoke {i with exceptional=i.normal} | _->assert false in
    Ssa_validate.check {ir with entry={ir.entry with terminator}});
  reject "callee resolution checked on exceptional edges" (fun()->Ssa_program.check_closed [ir]);
  reject "no modeled exceptional source" (fun()->ignore(Cmm_to_ssa.lower
    {f with fun_body=Ctrywith(c 1,exn,c 9,d)}));
  reject "malformed raise" (fun()->ignore(Cmm_to_ssa.lower
    {f with fun_body=Cop(Craise Raise_regular,[],d)}));
  reject "unauthorized static data" (fun()->ignore(Cmm_to_ssa.lower
    {f with fun_body=Cconst_symbol("arbitrary_static_object",d)}));
  Printf.printf "PASS synthetic exception rules: all three raise kinds; 7 invalid CFG/subset checks.\n"
