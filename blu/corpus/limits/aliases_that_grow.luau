--!strict
-- Each use of an alias needs another one with a larger type.
type G<T> = { v: T, next: H<{T}>? }
type H<T> = { v: T, next: G<{T}>? }
local x: G<number> = nil :: any
