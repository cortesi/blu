export type Edit = { old: string, new: string }
local edit: {
apply: (path: string, edits: { Edit }) -> (),
} = nil :: any
return edit