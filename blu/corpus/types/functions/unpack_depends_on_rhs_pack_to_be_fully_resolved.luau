
--!strict
local function id(x)
    return x
end
local u,v = id(3), id(id(44))
