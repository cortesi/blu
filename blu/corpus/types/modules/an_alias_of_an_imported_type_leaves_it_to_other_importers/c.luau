--!strict
local a = require("a")
type T = typeof(a.obj)
local function get(): T
type M = typeof(a.meta)
local m: M = a.meta
return a.obj
end
return get