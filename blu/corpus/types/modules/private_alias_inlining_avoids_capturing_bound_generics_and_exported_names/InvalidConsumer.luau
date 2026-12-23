--!strict
local Dep = require("Dep")
local fn_h: Dep.MakeFn<number> = nil :: any
local bad: string = fn_h("hello")
return bad
