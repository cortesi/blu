
function f<A>(foo: (A) -> ()): () end
function g<B...>(...: B...): () end
f(g)
    