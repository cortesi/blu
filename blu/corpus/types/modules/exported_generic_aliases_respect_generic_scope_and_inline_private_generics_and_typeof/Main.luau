--!strict
local Dep = require("Dep")
local box_str: Dep.Box<string> = {
value = "hello",
fallback = "world",
id = function<X>(x: X): X return x end,
}
local named: Dep.Named<boolean> = {
first = "label",
second = true,
tag = 10,
}
local fn_val: Dep.NumCall<string, boolean> = function(n: number): (string, boolean)
return tostring(n), n > 0
end
local with_typeof_str: Dep.WithTypeof<string> = {
item = "ok",
mirrored = "also_str",
priv_num = 1,
pub_bool = false,
}
local with_typeof_num: Dep.WithTypeof<number> = {
item = 7,
mirrored = 8,
priv_num = 9,
pub_bool = true,
}
return { box_str = box_str, named = named, fn_val = fn_val, with_typeof_str = with_typeof_str, with_typeof_num = with_typeof_num }