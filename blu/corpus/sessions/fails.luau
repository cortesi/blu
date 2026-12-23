local function inner(t)
    return t.field
end
function outer()
    print("before")
    local got = inner(nil)
    return got
end
outer()
