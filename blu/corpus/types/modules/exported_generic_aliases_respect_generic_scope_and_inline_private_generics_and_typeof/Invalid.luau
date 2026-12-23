--!strict
local Dep = require("Dep")
local bad_box: Dep.Box<string> = {
value = 123,
fallback = "world",
id = function<X>(x: X): X return x end,
}
local bad_named: Dep.Named<boolean> = {
first = "label",
second = "not_bool",
tag = "not_num",
}
return { bad_box = bad_box, bad_named = bad_named }