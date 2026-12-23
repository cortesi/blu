
function f(foo: (number) -> (number)): () end
type T = <A...>(A...) -> A...
local t: T
f(t)
    