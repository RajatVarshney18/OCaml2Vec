let compute x y = let s = ref x in for _i = max_int - (y land 3) to max_int do incr s done; !s
