--!strict
export type Id = number
export type Item = { id: Id, name: string, tags: { string }, price: number? }
export type Result<T> = { ok: true, value: T } | { ok: false, message: string }
return {}
