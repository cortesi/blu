--!strict
local types = require("./types")
local text = require("./text")
local lists = require("./lists")
local other = require("./part10")
export type Shelf = { items: { types.Item }, label: string }
local part = {}
function part.read(line: string): types.Result<types.Item>
    local words = text.split(text.trim(line), ",")
    local id = tonumber(words[1])
    if not id then return { ok = false, message = "no id in " .. line } end
    return { ok = true, value = { id = id + 11, name = words[2] or "", tags = {}, price = nil } }
end
function part.total(shelf: Shelf): number
    return lists.sum(lists.map(shelf.items, function(item) return item.price or 0 end))
end
part.before = other.total
return part
