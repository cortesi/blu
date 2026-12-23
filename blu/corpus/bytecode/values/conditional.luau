local function f(a, b)
    local x = if a then b else 1
    local y = if a then a else b
    local z = if b then a else b
    local w = if a == nil then "none" elseif a > b then x else y
    return if z then w else x
end
