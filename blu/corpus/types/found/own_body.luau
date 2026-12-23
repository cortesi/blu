--!strict
-- Inside its body, a function is no table.
local function indexed() return indexed.x end
local function written() written[1] = 2 end
function called() called.x = 1 end
