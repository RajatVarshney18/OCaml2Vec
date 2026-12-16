(* Test-only 64-bit memory and code-address model. Addresses are deterministic
   handles, not host pointers. No GC is simulated. Dispatch validates the actual
   closure's code/info words, rather than guessing a callee from a source name. *)
open Ocaml2vec
open Arithmetic_support
let create phrases =
  let heap=Tuple_heap.create() in
  let symbols=Hashtbl.create 32 and codes=Hashtbl.create 16 in
  let functions=List.filter_map(function Cmm.Cfunction f when f.fun_args<>[]->Some f | _->None) phrases in
  List.iteri(fun n f->let address=Int64.add 33554432L (Int64.of_int(16*n)) in
    Hashtbl.add symbols f.Cmm.fun_name address;Hashtbl.add codes address f) functions;
  Hashtbl.add symbols "camlStdlib" 1048576L;
  Hashtbl.add symbols "camlExample" 2097152L;
  Hashtbl.add heap.words 1048592L 16777216L; (* Stdlib Exit identity *)
  let symbol name=match Hashtbl.find_opt symbols name with
    | Some word->word | None->failwith("unresolved fixture symbol: "^name) in
  List.iteri(fun n (s:Cmm_closure.static)->
    let address=Int64.add 67108864L (Int64.of_int(48*n)) in
    Hashtbl.add symbols s.symbol address;
    Hashtbl.add heap.words (Int64.sub address 8L) (Int64.of_nativeint s.header);
    Hashtbl.add heap.words address (symbol s.code);
    Hashtbl.add heap.words (Int64.add address 8L) (Int64.of_nativeint s.info);
    Option.iter (fun direct -> Hashtbl.add heap.words (Int64.add address 16L) (symbol direct)) s.direct;
    Hashtbl.add heap.sizes address (if s.direct=None then 2 else 3)) (Cmm_closure.statics phrases);
  (* Reproduce only module-entry stores of known static closures. *)
  let rec address = function
    | Cmm.Cconst_symbol(name,_) -> symbol name
    | Cop(Cadda,[base;Cconst_int(n,_)],_) -> Int64.add (address base) (Int64.of_int n)
    | _ -> failwith "unexpected module slot" in
  let rec init env = function
    | Cmm.Csequence(a,b) -> init env a; init env b
    | Clet(binding,Cconst_symbol(name,_),body) when Hashtbl.mem symbols name ->
        init (Backend_var.Map.add (Backend_var.With_provenance.var binding) (symbol name) env) body
    | Clet(_,_,body) -> init env body
    | Cop(Cstore(Word_val,Root_initialization),[dest;Cvar v],_) ->
        Option.iter (Hashtbl.replace heap.words (address dest)) (Backend_var.Map.find_opt v env)
    | _ -> () in
  List.iter (function Cmm.Cfunction f when f.fun_name="camlExample__entry" ->
    init Backend_var.Map.empty f.fun_body | _ -> ()) phrases;
  let allocations=ref 0 in
  let memory op args=match op,args with
    | Cmm.Calloc,header::code::info::captures when Int64.logand header 255L=247L ->
        require(Int64.logand header 1023L=247L &&
          Int64.shift_right_logical header 10=Int64.of_int(2+List.length captures)) "invalid closure allocation header";
        (* Decode independently of the production header/info validator. *)
        let arity=Int64.shift_right info 56 in
        let layout=Int64.logand info 0x00ffffffffffffffL in
        require((arity=1L && layout=5L) ||
          (arity>1L && layout=7L && captures<>[] && Hashtbl.mem codes (List.hd captures)))
          "closure arity/startenv mismatch";
        require(Hashtbl.mem codes code) "closure code is not a function address";
        let base=Int64.add heap.next 8L in
        Hashtbl.add heap.words heap.next header;
        List.iteri(fun n word->Hashtbl.add heap.words(Int64.add base(Int64.of_int(8*n)))word) (code::info::captures);
        Hashtbl.add heap.sizes base (2+List.length captures);
        heap.next<-Int64.add base(Int64.of_int(8*(2+List.length captures)));
        incr allocations; base
    | _->Ref_heap.operation heap op args in
  let dispatch call target args =
    let f=match Hashtbl.find_opt codes target with Some f->f | None->failwith "unknown indirect code address" in
    let env,actuals=match List.rev args with
      | env::(_::_ as rest) -> env,List.rev rest
      | _ -> failwith "missing indirect argument or environment" in
    let n=List.length actuals in
    let info=Hashtbl.find heap.words (Int64.add env 8L) in
    let arity=Int64.to_int(Int64.shift_right info 56) in
    let slot=if n=1 then env else begin
      require(n=arity) "direct entry arity mismatch"; Int64.add env 16L
    end in
    require(Hashtbl.find heap.words slot=target) "indirect code/environment mismatch";
    (* The native ABI permits a closed function to ignore the final register. *)
    let count=List.length f.fun_args in
    require(count=n || count=n+1) "callee parameter mismatch";
    call f.fun_name (if count=n then actuals else args) in
  let outcome run=try
    let value=run() in
    require(Int64.logand value 1L=1L) "expected a tagged integer result";
    "ok:"^string_of_int(untag value) with
    Raised exn when exn=bounds_exception -> "raise:Invalid_argument"
    | Raised 16777216L -> "raise:Exit" in
  heap,symbol,memory,dispatch,outcome,allocations
