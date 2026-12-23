
local a = {}
a.x = 2
a = setmetatable(a, { __call = function(x) end })
    