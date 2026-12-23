local function name(whole) return whole.text end
local function other(whole) return whole.more end
return { name = name, other = other, text = "x", more = "y" }
