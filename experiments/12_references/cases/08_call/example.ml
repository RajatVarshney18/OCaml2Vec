let[@inline never] set (r : int ref) y = r := y
let compute r y = set r y; !r
