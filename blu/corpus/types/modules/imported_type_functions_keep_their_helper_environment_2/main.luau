--!strict
local dep = require("dep")
type function Identity(t) return types.number end
type Private<T> = number
local value: dep.Wrap<string> = "ok"
local bad: dep.Wrap<string> = 123
return value
