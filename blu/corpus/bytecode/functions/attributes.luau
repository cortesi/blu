@native
local function fast<T>(a: number, b: T): T
    type Local = { x: number }
    local c = a :: any
    return c + b :: any
end
type Shape = typeof(fast(1, function() return 2 end))
return fast
