
local json = require("core/json")

export type TypedQueue<T> = {
    push: (self: TypedQueue<T>, value: T) -> (),
    encode: (self: TypedQueue<T>, value: T) -> json.JsonValue,
}

local queue: {
    open: <T>(encode: (value: T) -> json.JsonValue) -> TypedQueue<T>,
} = nil :: any

return queue
