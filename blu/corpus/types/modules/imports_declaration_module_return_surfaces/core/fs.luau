export type Entry = { path: string }
local fs: {
read: (path: string) -> string,
} = nil :: any
return fs