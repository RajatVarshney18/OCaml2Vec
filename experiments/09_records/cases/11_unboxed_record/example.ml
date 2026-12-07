type box = { value : int } [@@unboxed]
let compute x y = { value = x + y }
