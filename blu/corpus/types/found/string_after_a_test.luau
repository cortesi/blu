--!strict
local function set(v)
    assert(type(v) == "string")
    v[3] = {}
end
set("12")
local function measure(v)
    print(v + 0)
    return #v
end
measure(1)
local function fine(v)
    if type(v) == "table" then v[3] = {} print(#v) end
    if type(v) == "string" then print(#v) end
end
fine({})
