type 'a box = { value : 'a; count : int }
let compute x y = { value = (x, y); count = x + y }
