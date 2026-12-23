-- The library functions that call back into a script. Each does the hard part in a pure function, which it gets
-- from `pure`. Errors and tracebacks leave these functions out.
local pure, print_line = ...

local text_of, error, type, select, resume, create = pure.text_of, error, type, select, coroutine.resume, coroutine.create
local line_of = pure.line_of

function tostring(...)
    local text, handler = text_of(...)
    if text then return text end
    text = handler((...))
    if type(text) == "number" then return (text_of(text)) end
    if type(text) ~= "string" then error("'__tostring' must return a string") end
    return text
end

local tostring = tostring

function print(...)
    local count = select("#", ...)
    local parts = {...}
    for i = 1, count do parts[i] = tostring(parts[i]) end
    print_line(line_of(parts, count))
end

local function unwrap(ok, ...)
    if ok then return ... end
    error((...), 0)
end

-- Raises an error unless an argument has the right type.
local function expect(at, name, kind, ...)
    if select("#", ...) < at then error("missing argument #" .. at .. " to '" .. name .. "' (" .. kind .. " expected)") end
    local got = type((select(at, ...)))
    if got ~= kind then error("invalid argument #" .. at .. " to '" .. name .. "' (" .. kind .. " expected, got " .. got .. ")") end
end

function coroutine.wrap(...)
    expect(1, "wrap", "function", ...)
    local co = create((...))
    return function(...) return unwrap(resume(co, ...)) end
end

local unpack = table.unpack
local pure_format = pure.format

function string.format(...)
    local text, first = pure_format(...)
    if text then return text end
    local args = {...}
    for _, at in {select(2, pure_format(...))} do args[at] = tostring(args[at]) end
    return pure_format(unpack(args, 1, select("#", ...)))
end

local gsub, gsub_matches, gsub_join = pure.gsub, pure.gsub_matches, pure.gsub_join

function string.gsub(...)
    local text, _, new = ...
    local kind = type(new)
    if kind ~= "function" and kind ~= "table" then return gsub(...) end
    local all, count, each = gsub_matches(...)
    for i = 1, count do
        local at = (i - 1) * each + 3
        local value
        if kind == "table" then
            value = new[all[at]]
        elseif each == 3 then
            value = new(all[at])
        else
            value = new(unpack(all, at, at + each - 3))
        end
        local got = type(value)
        if value and got ~= "string" and got ~= "number" then error("invalid replacement value (a string is expected)") end
        all[at] = value or false
    end
    return gsub_join(text, all, count, each), count
end

local gmatch_start, gmatch_next = pure.gmatch_start, pure.gmatch_next

function string.gmatch(...)
    local state = gmatch_start(...)
    return function() return gmatch_next(state) end
end

local codes_next, codes_text = pure.codes_next, pure.codes_text

function utf8.codes(...)
    return codes_next, codes_text(...), 0
end

local find, sort_plain, move, next = pure.find, pure.sort_plain, table.move, next

function table.find(...)
    -- `left` is where the first value is that only `__eq` can tell.
    local at, left = find(...)
    if not left then return at end
    local t, value = ...
    for i = left, math.huge do
        local v = rawget(t, i)
        if v == nil then return nil end
        if v == value then return i end
    end
end

-- Sorts the values from `first` to `last`, and keeps the order of equal ones.
local function sort(values, spare, first, last, less)
    if last <= first then return end
    local middle = first + (last - first + 1) // 2
    sort(values, spare, first, middle - 1, less)
    sort(values, spare, middle, last, less)
    local a, b, to = first, middle, first
    while a < middle and b <= last do
        local x, y = values[a], values[b]
        local swap
        if less then swap = less(y, x) else swap = y < x end
        if swap then
            spare[to] = y
            b += 1
        else
            spare[to] = x
            a += 1
        end
        to += 1
    end
    move(values, a, middle - 1, to, spare)
    move(spare, first, b - 1, first, values)
end

function table.sort(...)
    local count = sort_plain(...)
    if not count then return end
    local t, less = ...
    local values = move(t, 1, count, 1, {})
    sort(values, table.clone(values), 1, count, less)
    move(values, 1, count, 1, t)
end

function table.foreach(...)
    expect(1, "foreach", "table", ...)
    expect(2, "foreach", "function", ...)
    local t, f = ...
    local keys, values, count = {}, {}, 0
    for k, v in next, t do
        count += 1
        keys[count] = k
        values[count] = v
    end
    for i = 1, count do
        local result = f(keys[i], values[i])
        if result ~= nil then return result end
    end
end

function table.foreachi(...)
    expect(1, "foreachi", "table", ...)
    expect(2, "foreachi", "function", ...)
    local t, f = ...
    for i = 1, rawlen(t) do
        local result = f(i, rawget(t, i))
        if result ~= nil then return result end
    end
end
