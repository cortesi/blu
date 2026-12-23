export type Job = { title: string }
export type MessageEnvelope = {
    id: string,
    available_at: string?,
}
export type ReceiveOptions = { wait_seconds: number? }
export type ReleaseOptions = { available_at: string? }
export type Message = { envelope: MessageEnvelope, value: Job }
export type Lease = Message & {
    ack: (self: Lease) -> (),
    release: (self: Lease, options: ReleaseOptions?) -> (),
}
export type JobsQueue = {
    address: string,
    receive: (self: JobsQueue, options: ReceiveOptions?) -> Lease?,
}
export type __ConformanceModule = {
    read address: string,
    read receive: (self: JobsQueue, options: ReceiveOptions?) -> Lease?,
}
local jobs: {
    address: string,
    receive: (self: JobsQueue, options: ReceiveOptions?) -> Lease?,
} = nil :: any
return jobs
