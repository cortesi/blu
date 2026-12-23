local function f(a, b, c)
    if a and b then print(1) end
    if a or b then print(2) else print(3) end
    if (a or b) and c then print(4) elseif not a and not b then print(5) else print(6) end
    if a and true then print(7) end
    if a() and false then print(8) else print(9) end
    if a == 1 or b < c and not c.done then print(10) end
end
