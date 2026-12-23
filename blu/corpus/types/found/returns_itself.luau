--!strict
local builder = {}
function builder.with(v) return builder end
builder.with(1).with("x")
local function each(s) print(s) return each end
each("foo")(1)
builder.with(1).without("x")
