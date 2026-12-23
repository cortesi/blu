-- The plain functions of `string`.
local function try(f, ...) print(pcall(f, ...)) end
local s = "hello world"
for _, i in {1, 0, -1, 5, -5, 11, 12, 100, -100, 2^53, -2^60, 1.9, "3"} do
    print(i, s:sub(i), s:sub(1, i), s:sub(i, i), s:byte(i), s:sub(i, 6), s:sub(3, i))
end
print(s:byte(1, -1)) print(s:byte(3, 1)) print(("").byte("")) print(string.byte("abc", 2, 3)) print(string.byte(65))
print(string.char(), string.char(72, 105), #string.char(0, 255, 10), string.char("65"))
print(s:len(), string.len(12.5), string.len("\0\0"), #s)
print(s:upper(), ("ÀbC1"):upper(), ("ABC xyz"):lower(), s:reverse(), (""):reverse(), string.upper(1e100))
print(("ab"):rep(3), ("ab"):rep(0), ("ab"):rep(-1), (""):rep(1e9), ("x"):rep(2.9), #("abc"):rep(1000))
print(table.concat(("a,b,,c,"):split(), "|"), #(""):split(), #(""):split(""), table.concat(("abc"):split(""), "|"))
print(table.concat(("one--two--three-"):split("--"), "|"), table.concat(("x"):split("xyz"), "|"), #("aaa"):split("a"), table.concat((12.5):split and {} or string.split(12.5, "."), "|"))
print(("x").len, s.nothing, getmetatable("").__index == string, #getmetatable("").__index)
try(string.sub) try(string.sub, "a") try(string.sub, "a", "b") try(string.sub, {}, 1) try(string.sub, "abc", 1, {}) try(string.rep, "a")
try(string.rep, "abc", 1e10) try(string.char, 256) try(string.char, -1) try(string.char, 65, "x") try(string.byte, nil) try(string.byte, "a", {})
try(string.upper) try(string.lower, true) try(string.len) try(string.reverse, nil) try(string.split) try(string.split, "a", {}) try(string.split, nil, ",")
try(function() return ("x"):nothing() end) try(function() return ("x") + 1 end) try(function() return #5 end) try(function() ("x").y = 1 end)
print(("10") + 5, "3" * "4", -"2", "7" // 2, 10 .. 20)
print(("%d items"):format(3), `{1 + 1} {"two"} {nil} {true} {{1}[1]}`)
