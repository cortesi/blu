
local json = require("core/json")

export type QueueHandler<T> = {
    encode: (value: T) -> json.JsonValue,
}

return {}
