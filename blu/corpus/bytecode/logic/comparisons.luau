local function f(a, b)
    local eq, ne = a == b, a ~= b
    local lt, ge = a < b, a >= b
    if a == nil then return 1 end
    if b ~= true then return 2 end
    if a == 3 then return 3 end
    if "x" == b then return 4 end
    if not (a > b) then return 5 end
    return eq, ne, lt, ge, a <= 10
end
