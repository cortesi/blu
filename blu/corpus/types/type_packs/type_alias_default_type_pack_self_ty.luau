
type Y<T, U... = ...T> = { a: T, b: (U...) -> T }

local a: Y<number>
    