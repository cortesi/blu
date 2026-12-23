--!strict
type Config = {size: number, names: {string}}
local config: Config = table.freeze({size = 1, names = {"a"}})
local t = table.freeze({ a = 1 })
print(t.a + 1)
t.a = 2
local list = table.freeze({1, 2})
list[1] = 3
local object = table.freeze(setmetatable({a = 1}, {__index = {b = 1}}))
print(object.b)
object.a = 2
local function show(c: Config) end
show(config)
show(table.freeze({size = 1, names = {"b"}}))
