
function f(foo: () -> ()): () end
type T = <A...>(A...) -> A...
local t: T
f(t)
    