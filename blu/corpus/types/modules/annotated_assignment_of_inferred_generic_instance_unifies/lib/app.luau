local rowset = require("lib/rowset")
type Item = { kind: string }
local inner: rowset.Rowset<Item> = rowset.mk((nil :: any) :: Item)
return { inner = inner }