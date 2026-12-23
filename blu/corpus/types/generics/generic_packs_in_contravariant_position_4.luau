
function f(foo: <A...>(A...) -> A...): () end
type T = <B..., C...>(B...) -> C...
local t: T
f(t)
    