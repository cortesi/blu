
function foo(x: any, y)
    if x then
        return x._status
    end
    return y
end
