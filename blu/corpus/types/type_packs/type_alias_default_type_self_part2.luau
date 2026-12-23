
type Y<T, U = (T, T) -> string> = { a: T, b: U }

local a: Y<number>
    