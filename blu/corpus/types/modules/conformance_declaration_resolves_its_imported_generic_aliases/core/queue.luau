
export type QueueHandler<T> = {
    handle: (job: T) -> (),
}

local queue: {
    handler: <T>(handle: (job: T) -> ()) -> QueueHandler<T>,
} = nil :: any

return queue
