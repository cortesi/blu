
type Alias<Generic> = typeof(getmetatable(... :: Generic))

type Value = { x: number, y: number }
type Meta = setmetatable<Value, { __len : (Value) -> number }>

local foo: Alias<Meta>

local x: number = foo.__len({ x = 1, y = 2})

return foo
    