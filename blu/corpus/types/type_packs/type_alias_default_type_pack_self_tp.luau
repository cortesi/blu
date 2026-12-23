
type Y<T..., U... = T...> = { a: (T...) -> U... }
local a: Y<number, string>
    