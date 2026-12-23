-- Splits a program into words, one byte at a time
local source = string.rep([[
local total = 0 -- a comment
for i = 1, 10 do
    if i % 2 == 0 then total = total + i * 1.5 end
end
print("total is", total)
]], 3)

local KEYWORDS = { ["local"] = true, ["for"] = true, ["do"] = true, ["if"] = true, ["then"] = true, ["end"] = true }

local function isDigit(c) return c >= 48 and c <= 57 end
local function isLetter(c) return (c >= 97 and c <= 122) or (c >= 65 and c <= 90) or c == 95 end
local function isSpace(c) return c == 32 or c == 10 or c == 9 end

local function tokens(text)
    local out = {}
    local at, size = 1, #text
    local function push(kind, from, to)
        out[#out + 1] = { kind = kind, text = string.sub(text, from, to) }
    end
    while at <= size do
        local c = string.byte(text, at)
        local start = at
        if isSpace(c) then
            at += 1
        elseif isLetter(c) then
            while at <= size and (isLetter(string.byte(text, at)) or isDigit(string.byte(text, at))) do at += 1 end
            local word = string.sub(text, start, at - 1)
            push(if KEYWORDS[word] then "keyword" else "name", start, at - 1)
        elseif isDigit(c) then
            while at <= size and (isDigit(string.byte(text, at)) or string.byte(text, at) == 46) do at += 1 end
            push("number", start, at - 1)
        elseif c == 34 then
            at += 1
            while string.byte(text, at) ~= 34 do at += 1 end
            at += 1
            push("string", start, at - 1)
        elseif c == 45 and string.byte(text, at + 1) == 45 then
            while at <= size and string.byte(text, at) ~= 10 do at += 1 end
        else
            at += 1
            push("symbol", start, start)
        end
    end
    return out
end

local counts = {}
for _, token in ipairs(tokens(source)) do
    counts[token.kind] = (counts[token.kind] or 0) + 1
end
return `{counts.keyword} {counts.name} {counts.number} {counts.string} {counts.symbol}`
