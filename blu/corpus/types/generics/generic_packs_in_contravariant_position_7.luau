
function f(foo: () -> ()): () end
type T = <A...>() -> A...
local t: T
f(t)
    