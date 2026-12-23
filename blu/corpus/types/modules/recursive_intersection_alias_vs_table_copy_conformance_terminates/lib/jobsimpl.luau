local queue = require("lib/queuecore")
type Job = { title: string }
local function encode(value: Job): queue.JsonValue
    return { title = value.title }
end
local function decode(value: queue.JsonValue): Job
    local object = queue.object(value, "job")
    return { title = queue.string(object.title, "title") }
end
return queue.define(encode, decode)
