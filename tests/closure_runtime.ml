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
    let address=Int64.add 67108864L (Int64.of_int(32*n)) in
    Hashtbl.add symbols s.symbol address;
    Hashtbl.add heap.words (Int64.sub address 8L) (Int64.of_nativeint s.header);
    Hashtbl.add heap.words address (symbol s.code);
    Hashtbl.add heap.words (Int64.add address 8L) (Int64.of_nativeint s.info);
    Hashtbl.add heap.sizes address 2) (Cmm_closure.statics phrases);
  let allocations=ref 0 in
  let memory op args=match op,args with
    | Cmm.Calloc,header::code::info::captures when Int64.logand header 255L=247L ->
        require(Int64.logand header 1023L=247L &&
          Int64.shift_right_logical header 10=Int64.of_int(2+List.length captures)) "invalid closure allocation header";
        (* Decode independently of the production header/info validator. *)
        require(Int64.shift_right info 56=1L && Int64.logand info 0x00ffffffffffffffL=5L)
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
    match args with
    | [arg;env] ->
        require(Hashtbl.find heap.words env=target) "indirect code/environment mismatch";
        require(Hashtbl.find heap.words(Int64.add env 8L)=72057594037927941L) "invalid indirect closure info";
        (* A closed unary function may omit the unused environment formal.
           The native calling convention permits the extra supplied register. *)
        let args=match List.length f.fun_args with 1->[arg] | 2->[arg;env]
          | _->failwith "indirect target outside unary ABI" in
        call f.fun_name args
    | _->failwith "unary indirect call requires argument and environment" in
  let outcome run=try "ok:"^string_of_int(untag(run())) with
    Raised 16777216L -> "raise:Exit" in
  heap,symbol,memory,dispatch,outcome,allocations
