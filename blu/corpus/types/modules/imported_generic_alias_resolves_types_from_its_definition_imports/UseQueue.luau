
--!strict
local queue = require("core/queue")

local writer: queue.TypedQueue<string> = queue.open(function(value) return value end)
writer:push("block-a")
writer:push("block-b")

return writer:encode("value")
