-- The direct call and generic for must coerce and advance the same control.
local step, state = ipairs({10, 20, 30})
for _, control in {"0", "0.5", 0.5, -0.5, 4294967296, -4294967296, math.nan, -math.huge} do
    local i, value = step(state, control)
    assert(i == 1 and value == 10)

    local count = 0
    for k, v, extra in step, state, control do
        count += 1
        assert(k == count and v == count * 10 and extra == nil)
    end
    assert(count == 3)
end
assert(select("#", step(state, 3)) == 0)
assert(not pcall(step, state))

local function first(t, control)
    for k, v in step, t, control do return k, v end
end
for _, next_key in {step, first} do
    for _, sample in {{2147483647, -2147483648}, {math.huge, 0}, {"-1.75", 0}} do
        local k, v = next_key({[sample[2]] = "found"}, sample[1])
        assert(k == sample[2] and v == "found")
    end
    for _, control in {false, {}, "invalid"} do
        local ok, message = pcall(next_key, state, control)
        assert(not ok and string.find(message, "number expected", 1, true))
    end
    assert(not pcall(next_key, state, nil))
end

-- Only pairs reuses its iterator. Neither iterator has a name.
local walk = pairs({})
assert(walk ~= next and walk == pairs({}))
assert(debug.info(walk, "n") == "" and debug.info(next, "n") == "next")
assert(step ~= ipairs({}) and debug.info(step, "n") == "")
local ok, message = pcall(walk, false)
assert(not ok and string.find(message, "argument #1 (table expected", 1, true))

collectgarbage()
assert(walk == pairs({}) and walk({42}) == 1 and step({42}, 0) == 1)
return "OK"
