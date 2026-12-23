
--!strict
local function read(v: buffer | boolean)
end

local function foo(bar: noread)
    bar.value = 42
    bar.value += -15
    read(bar.value)
    read(bar.value > 15)
end
    