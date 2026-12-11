(* Test-only initialized exception tables. We inspect structured module-entry
   stores to locate custom constructors; module startup itself is not lowered. *)
open Arithmetic_support
let create phrases =
  let heap=Tuple_heap.create() in
  let names=Hashtbl.create 8 and bindings=Hashtbl.create 8 in
  let next=ref 16777216L in
  let descriptor name =
    let address= !next in next:=Int64.add address 32L;
    Hashtbl.add names address name;
    (* Descriptor field 0 is a name-string pointer, not another constructor. *)
    Hashtbl.add heap.words address (Int64.add address 16L); address in
  let symbol = function "camlStdlib"->1048576L | "camlExample"->2097152L
    | name->failwith("unsupported fixture data root: "^name) in
  List.iter(fun(offset,name)->Hashtbl.add heap.words (Int64.add (symbol "camlStdlib") offset) (descriptor name))
    [16L,"Exit";56L,"Not_found"];
  let rec address = function
    | Cmm.Cconst_symbol(name,_) -> symbol name
    | Cop(Cadda,[base;Cconst_int(n,_)],_)->Int64.add(address base)(Int64.of_int n)
    | _->failwith "unexpected exception table address" in
  let rec entry = function
    | Cmm.Clet(binding,Cop(Calloc,(Cconst_natint(2296n,_)|Cconst_int(2296,_))::_,_),body) ->
        let v=Backend_var.With_provenance.var binding in
        let name=Backend_var.name v in
        Hashtbl.add bindings v (descriptor name); entry body
    | Clet(_,_,body)->entry body
    | Csequence(a,b)->entry a;entry b
    | Cop(Cstore(Word_val,Root_initialization),[dest;Cvar v],_) when Hashtbl.mem bindings v ->
        Hashtbl.add heap.words (address dest) (Hashtbl.find bindings v)
    | _->() in
  List.iter(function Cmm.Cfunction f when f.fun_name="camlExample__entry"->entry f.fun_body | _->()) phrases;
  let outcome run = try "ok:" ^ string_of_int(untag(run())) with Raised exn ->
    match Hashtbl.find_opt names exn with
    | Some name->"raise:"^name
    | None -> let constructor=Hashtbl.find heap.words exn in
        let name=Hashtbl.find names constructor in
        let payload=Hashtbl.find heap.words(Int64.add exn 8L) in
        "raise:"^name^":"^string_of_int(untag payload) in
  heap,symbol,outcome
