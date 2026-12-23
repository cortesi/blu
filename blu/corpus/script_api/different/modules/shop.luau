export type Item = { sku: string }
local module: { read find: (id: number) -> Item?, read lock: (door: Door) -> Order, read ["odd name"]: () -> () } = nil :: any
return module
