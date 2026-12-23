--!strict
local m = require("first")
local m = require("second")
local ok: m.OnlySecond = "ok"
local bad: m.OnlyFirst = 1
return ok
