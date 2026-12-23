-- The function returns after the `if`, and detaches the captured local first.
local function f(a)
    local n = 1
    keep(function() n += 1 end)
    if a then print(n) end
end
