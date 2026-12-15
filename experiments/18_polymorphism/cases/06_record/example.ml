type 'a box = { value : 'a }
let[@inline never] unbox b = b.value
let compute x y = unbox {value=x} - snd (unbox {value=(x,y)})
