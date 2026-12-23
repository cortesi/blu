local function f(t, iter)
    for k, v in pairs(t) do print(k, v) end
    for i, v in ipairs(t) do print(i, v) end
    for k in next, t do print(k) end
    for a, b, c in t do print(a, b, c) end
    for x in iter(t), t do print(x) end
    for x in t:each() do print(x) end
end
