local Shapes = require("lib/shapes")
type Sub = {
method: (self: Shapes.Sub) -> number,
extra: string,
}
type Sup = { method: (self: Shapes.Sup) -> number }
local sub: Sub = nil :: any
local sup: Sup = sub
return sup