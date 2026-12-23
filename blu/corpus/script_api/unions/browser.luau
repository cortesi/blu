export type Options = { storage: "memory" } | { storage: "disk", reason: string }
export type Module = { open: (options: Options) -> () }
return {} :: Module
