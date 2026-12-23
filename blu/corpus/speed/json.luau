-- Writes values as text and reads them back
local ESCAPES = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n" }

local function quote(text)
    return '"' .. string.gsub(text, '["\\\n]', ESCAPES) .. '"'
end

local encode
local function encodeList(list)
    local out = {}
    for i, v in ipairs(list) do out[i] = encode(v) end
    return "[" .. table.concat(out, ",") .. "]"
end

local function encodeObject(object)
    local keys = {}
    for k in pairs(object) do keys[#keys + 1] = k end
    table.sort(keys)
    for i, k in ipairs(keys) do keys[i] = quote(k) .. ":" .. encode(object[k]) end
    return "{" .. table.concat(keys, ",") .. "}"
end

function encode(value)
    local kind = type(value)
    if kind == "string" then return quote(value) end
    if kind == "number" or kind == "boolean" then return tostring(value) end
    if kind == "table" then
        if #value > 0 then return encodeList(value) else return encodeObject(value) end
    end
    return "null"
end

local function decode(text)
    local at = 1
    local value

    local function peek() return string.sub(text, at, at) end
    local function skip(expected)
        if peek() ~= expected then error(`expected {expected} at {at}`) end
        at += 1
    end

    local function str()
        skip('"')
        local parts = {}
        while peek() ~= '"' do
            local c = peek()
            if c == "\\" then
                at += 1
                c = peek()
                if c == "n" then c = "\n" end
            end
            parts[#parts + 1] = c
            at += 1
        end
        skip('"')
        return table.concat(parts)
    end

    local function list(close, item)
        at += 1
        if peek() ~= close then
            item()
            while peek() == "," do
                at += 1
                item()
            end
        end
        skip(close)
    end

    function value()
        local c = peek()
        if c == '"' then return str() end
        if c == "[" then
            local out = {}
            list("]", function() out[#out + 1] = value() end)
            return out
        end
        if c == "{" then
            local out = {}
            list("}", function()
                local key = str()
                skip(":")
                out[key] = value()
            end)
            return out
        end
        for word, meaning in { ["true"] = true, ["false"] = false } do
            if string.sub(text, at, at + #word - 1) == word then
                at += #word
                return meaning
            end
        end
        local from, to = string.find(text, "^-?%d+%.?%d*", at)
        if not from then error("unexpected " .. c) end
        at = to + 1
        return tonumber(string.sub(text, from, to))
    end

    return value()
end

local data = {
    title = 'A "quoted" title\nin two lines',
    tags = { "one", "two", "three" },
    size = { width = 10.5, height = 20 },
    open = true,
    points = {},
}
for i = 1, 12 do data.points[i] = { x = i, y = i * i, label = "p" .. i } end

local text = encode(data)
for _ = 1, 3 do text = encode(decode(text)) end
return text
