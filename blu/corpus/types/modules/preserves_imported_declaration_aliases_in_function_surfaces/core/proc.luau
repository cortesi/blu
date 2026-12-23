
export type ProcessId = string
export type ProcessName = string
export type ProcessRef = ProcessId | { name: ProcessName }
export type Process =
    {
        id: ProcessId,
        name: ProcessName?,
        state: "running",
    }
    | {
        id: ProcessId,
        name: ProcessName?,
        state: "ok",
        value: unknown?,
    }
local proc: {
    get: (process: ProcessRef) -> Process?,
} = nil :: any
return proc
