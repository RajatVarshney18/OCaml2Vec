let compute (r : int ref) y = let alias = r in alias := y; !r
