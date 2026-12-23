
function f(foo: (...number) -> number): () end
type T = <A...>(A...) -> number
local t: T
f(t)
    