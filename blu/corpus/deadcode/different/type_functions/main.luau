type function inner() return types.number end
type function outer() return inner() end
type function spare() return types.string end
type Generic<T> = { value: T }
type Used = Generic<outer<>>
type Unused = Generic<Used>
local function f(x: Used) return x.value end
return { f = f }
