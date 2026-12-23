
local _ = function():((...any)->(...any),()->())
    return function() end, function() end
end
for y in _() do
end
    