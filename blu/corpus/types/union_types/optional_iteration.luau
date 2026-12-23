
function foo(values: {number}?)
    local s = 0
    for _, value in values do
        s += value
    end
end
    