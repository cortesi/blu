
export type MessageEnvelope = {
    id: string,
}

export type ReleaseOptions = {
    available_at: string?,
}

export type Lease<T> = {
    envelope: MessageEnvelope,
    value: T,
    ack: (self: Lease<T>) -> (),
    release: (self: Lease<T>, options: ReleaseOptions?) -> (),
}

export type QueueOptions<T> = {
    handle: ((lease: Lease<T>) -> ())?,
}

export type TypedQueue<T> = {
    value: T,
}

local queue: {
    define: <T>(options: QueueOptions<T>?) -> TypedQueue<T>,
} = nil :: any

return queue
