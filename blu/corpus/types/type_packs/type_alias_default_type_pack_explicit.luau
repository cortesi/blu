
type Y<T... = (string, number)> = { a: (T...) -> () }
local a: Y<>
    