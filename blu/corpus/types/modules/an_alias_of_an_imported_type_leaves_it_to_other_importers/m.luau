--!strict
local mt = {}
mt.__index = mt
return setmetatable({ x = 1 }, mt)