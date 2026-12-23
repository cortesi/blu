-- Without the return at the end, the code would run past it.
local function f(a)
    if a then return 1 else end
end
return f
