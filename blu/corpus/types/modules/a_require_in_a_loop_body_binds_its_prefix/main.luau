--!strict
for _ = 1, 2 do
    local fs = require("fs")
    local entries: { fs.Entry } = {}
    print(entries)
end
for _, name in { "a" } do
    local fs = require("fs")
    local entry: fs.Entry = { name = name }
    print(entry)
end
while math.random() > 0.5 do
    local fs = require("fs")
    local entry: fs.Entry? = nil
    print(entry)
end
repeat
    local fs = require("fs")
    local entry: fs.Entry? = nil
until entry == nil
return nil
