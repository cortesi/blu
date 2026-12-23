--!strict
local edit = require("core/edit")
return edit.apply("notes.txt", {
{ old = "TODO" },
})