
local json = require("core/json")
export type TypedQueue<T> = {
    encode: (self: TypedQueue<T>, value: T) -> json.JsonValue,
}
return {}
