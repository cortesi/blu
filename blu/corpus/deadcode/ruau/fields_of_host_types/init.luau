local reader = require("./reader")
local function run(): number
    local out: { reader.Opened } = {}
    table.insert(out, { frame_id = "f1", selector = "#btn" })
    return reader.take(out)
end
return { run = run }
