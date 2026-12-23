local function f(n)
    for i = 1, n do print(i) end
    for i = n, 1, -1 do
        i += 1
        print(i)
    end
    for i = n(), n(1), n(2) do local saved = function() i = i + 1 end end
end
