local outer = 1
type function f(x) local inner = 2 return outer, inner, function() return x, inner end end
export type function g() return outer end
type function 1() end
