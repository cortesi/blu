local rowset = require("lib/rowset")
type Item = { kind: string }
local inner = rowset.mk((nil :: any) :: Item)
local n = inner:transaction(function(txn) return txn:count() end)
return { n = n }