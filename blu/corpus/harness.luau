-- What the scripts expect of the program that runs them. Returns the metatable for vectors.
_G = ...
limitedstack = true
-- The scripts think that the main function may yield, and in blu it can't.
local plain_isyieldable = coroutine.isyieldable
coroutine.isyieldable = function() return coroutine.running() == nil or plain_isyieldable() end
is_native_if_supported = function() return true end
setblockallocations = function(on) assert(type(on) == "boolean") end
cxxthrow = function() error("oops", 0) end
local function pcallThenMultiplier(fn)
    local ok, value = pcall(fn)
    return ok and value or -1
end
pcallThenCall = function(first, second)
    return pcallThenMultiplier(first) * second()
end
pcallThenPcall = function(first, second)
    local multiplier = pcallThenMultiplier(first)
    local ok, value = pcall(second)
    return multiplier * (ok and value or -1)
end
function singleYield()
    coroutine.yield(2)
    return 4
end
function multipleYields(base)
    for position = 1, 3 do
        coroutine.yield(base + position)
    end
    return base + 4
end
function multipleYieldsWithNestedCall(base, nestedYields)
    if nestedYields then
        coroutine.yield(105)
        coroutine.yield(115)
    else
        coroutine.yield(110)
    end
    coroutine.yield(base + 200)
    return base + 210
end
function passthroughCall(fn, x, y)
    return (fn(x, y))
end
passthroughCallMoreResults = passthroughCall
passthroughCallArgReuse = passthroughCall
function passthroughCallVaradic(fn, ...)
    return fn(...)
end
passthroughCallWithState = passthroughCallVaradic
local function build_rtti(value, seen)
    if type(value) ~= "table" then
        return type(value)
    end
    if seen[value] then
        return {}
    end
    seen[value] = true

    local out = {}
    for k, v in pairs(value) do
        if type(k) == "string" then
            out[k] = build_rtti(v, seen)
        end
    end
    setmetatable(out, {
        __index = function(_, k)
            if type(k) == "string" then
                return build_rtti(rawget(value, k), {})
            end
        end
    })
    return out
end
local global_index = {}
for k, v in pairs(_G) do
    global_index[k] = v
end
RTTI = build_rtti(global_index, {})
setmetatable(global_index, {
    __index = function(_, k)
        return rawget(_G, k)
    end
})
setmetatable(_G, { __index = global_index })
local function checkvec(b, n)
    if b == nil then
        error("missing argument #" .. n .. " (vector expected)")
    elseif type(b) ~= "vector" then
        error("invalid argument #" .. n .. " (vector expected, got " .. type(b) .. ")")
    end
end
return {
    __index = function(v, k)
        if k == "Magnitude" then return vector.magnitude(v)
        elseif k == "Unit" then return vector.normalize(v)
        elseif k == "Dot" then return function(a, b) checkvec(b, 2) return vector.dot(a, b) end
        elseif k == "Cross" then return function(a, b) checkvec(b, 2) return vector.cross(a, b) end
        else error("attempt to index vector with '" .. tostring(k) .. "'") end
    end,
}
