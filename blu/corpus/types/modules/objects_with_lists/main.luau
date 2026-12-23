local queue = require("queue")
local a = queue.plain()
a.items[1] = "text"
local b = queue.plain()
b.items[1] = 2
local wrong: number = a.items[1]
local right: number = b.items[1]
local function fresh()
    local q = queue.new()
    return q
end
local c, d = fresh(), fresh()
c.items[1] = "text"
d.items[1] = 2
local kept = queue.keep("x")
local text: string = kept.kept
local bad: number = kept.kept
return nil
