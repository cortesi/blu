export type JsonScalar = nil | boolean | number | string
export type JsonArray = { JsonValue }
export type JsonObject = { [string]: JsonValue }
export type JsonValue = JsonScalar | JsonArray | JsonObject
export type MessageEnvelope = {
    id: string,
    available_at: string?,
}
export type ReceiveOptions = { wait_seconds: number? }
export type ReleaseOptions = { available_at: string? }
export type Lease<T> = {
    envelope: MessageEnvelope,
    value: T,
    ack: (self: Lease<T>) -> (),
    release: (self: Lease<T>, options: ReleaseOptions?) -> (),
}
export type Encoder<T> = (value: T) -> JsonValue
export type Decoder<T> = (value: JsonValue) -> T
export type TypedQueue<T> = {
    address: string,
    receive: (self: TypedQueue<T>, options: ReceiveOptions?) -> Lease<T>?,
}
local queue: {
    define: <T>(encode: Encoder<T>, decode: Decoder<T>) -> TypedQueue<T>,
    object: (value: JsonValue, label: string?) -> { [string]: JsonValue },
    string: (value: JsonValue, label: string?) -> string,
} = nil :: any
return queue
