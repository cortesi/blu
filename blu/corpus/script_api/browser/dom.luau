export type Node = { id: string }
export type Module = { find: (id: string) -> Node }
return {} :: Module
