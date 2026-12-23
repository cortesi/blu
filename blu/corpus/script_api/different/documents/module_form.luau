export type Order = { id: number }
-- The module.
local module: { read find: (id: number) -> Order?, read ["odd name"]: () -> () } = nil :: any
return module
