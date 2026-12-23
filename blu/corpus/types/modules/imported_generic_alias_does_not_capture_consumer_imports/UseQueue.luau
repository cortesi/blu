
--!strict
local queue = require("core/queue")
local json = require("other/json")
local writer: queue.TypedQueue<string> = nil :: any
local encoded: json.JsonValue = writer:encode("value")
return encoded
