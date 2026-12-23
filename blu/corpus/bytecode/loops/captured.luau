local function f(list)
    local out = {}
    for i, v in list do
        local count = 0
        out[i] = function() count += v return count end
        if v == 3 then break end
        if v == 4 then continue end
        print(count)
    end
    repeat
        local x = f()
        out[1] = function() x = nil end
    until x
    return out
end
