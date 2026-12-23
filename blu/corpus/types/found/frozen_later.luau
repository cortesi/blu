--!strict
local t = { x = 1, list = { 1 } }
table.freeze(t.list)
t.list[1] = 2
t.list[#t.list + 1] = 3
t.x += 1
table.freeze(t)
t.x += 1
t["x"] = 2
function t.f() end
local u = table.freeze({ x = 1 })
table.freeze(u)
-- Of these, nothing is wrong.
type Config = { size: number }
local config: Config = { size = 1 }
table.freeze(config)
local function area(c: Config) return c.size * c.size end
print(area(config))
local maybe = { x = 1 }
if config.size > 1 then table.freeze(maybe) end
maybe.x = 2
maybe = { x = 3 }
table.freeze(maybe)
maybe = { x = 4 }
maybe.x = 5
for _ = 1, 3 do
    local each = { n = 0 }
    each.n = 1
    table.freeze(each)
end
-- What a frozen table lacks goes to `__newindex`.
local log = setmetatable({ x = 1 }, { __newindex = function(t: any, k: any, v: any) print(k, v) end })
table.freeze(log)
log["y"] = 2
