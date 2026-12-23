
function f(foo: <B...>(B...) -> B...): () end
type T = <A...>(A...) -> A...
local t: T
f(t)
    