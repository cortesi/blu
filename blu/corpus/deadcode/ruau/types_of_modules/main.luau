local shapes = require("./shapes")
local again = shapes
local only_types = require("./only_types")
local x: again.Shape = { sides = 3 }
local function f(t: only_types.T) return t, x end
return { f = f }
