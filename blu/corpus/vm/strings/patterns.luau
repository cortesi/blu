-- find, match, gmatch and gsub.
local function try(f, ...) print(pcall(f, ...)) end
local texts = {"", "a", "hello world", "key = value", "  spaced  out  ", "a.b.c", "[[x]]", "f(a(b)c)d", "THE (quick) fox", "12:34:56", "aaa", "x^y$z", "\0nul\0", "tab\there"}
local patterns = {"", "a", "l+", "l-", "l*", "o", ".", ".-", "%a+", "%w+", "%s", "%S+", "%d+", "(%d+):(%d+)", "^%s*(.-)%s*$", "^a", "a$", "^$", "$", "%.", "[%w_]+", "[^%s]+",
    "[a-c]+", "[]x]", "[^]]+", "%b()", "%f[%w]%w+", "%f[%W]", "()ll()", "(a)(b)?", "(.)%1", "(%w)(%w*)", "[%a-z]", "[a-]", "%x+", "%p+", "%c", "%u+", "%l+", "%g+", "%z", "%A+", "%%", "x*", "a?b", "%$z", "^x%^", "(h)(e)(l)(l)(o)"}
for _, p in patterns do
    for _, s in texts do
        local words = {}
        for a, b in s:gmatch(p) do words[#words + 1] = tostring(a) .. "/" .. tostring(b) end
        print(p, s, s:find(p))
        print(s:match(p)) print(s:gsub(p, "<%0>")) print(table.concat(words, " "))
    end
end
print(("hello"):find("l", 1, true), ("a.b"):find(".", 1, true), ("a.b"):find("%.", 1, true), ("hello"):find("l", 4), ("hello"):find("l", -2), ("hello"):find("", 6), ("hello"):find("", 7), ("hello"):find("h", -100))
print(("hello"):match("l+", 4), ("hello"):match("x"), ("hello"):match("", 10), ("2024-01-02"):match("(%d+)-(%d+)-(%d+)"))

print(("hello world"):gsub("o", "0", 1)) print(("hello"):gsub("", "-")) print(("abc"):gsub("%w", "%0%0")) print(("abc def"):gsub("(%w+) (%w+)", "%2 %1"))
print(("abc"):gsub("b", "%%")) print(("abc"):gsub("()", "%1")) print(("abc"):gsub("b", 5)) print(("abc"):gsub("x", "y")) print(("abc"):gsub("a", "b", 0)) print(("abc"):gsub("a", "b", -1))
print(("$name is $age"):gsub("%$(%w+)", {name = "Ann", age = 42})) print(("$a $b $c"):gsub("%$(%w+)", {a = false, b = "B"}))
print(("abc"):gsub("%w", function(c) if c == "b" then return nil end return c:upper() end)) print(("k=v"):gsub("(%w)=(%w)", function(a, b) return b .. a, "ignored" end))
print(("abc"):gsub("()(%w)", function(at, c) return at end)) print(("abc"):gsub("b", function() return false end)) print(("abc"):gsub("^a", "x")) print(("aaa"):gsub("^a", "x"))
print(("abc"):gsub("%w", setmetatable({}, {__index = function(_, k) return k .. "!" end})))
local co = coroutine.wrap(function() return (("ab"):gsub("%w", function(c) return "" .. #c end)) end) print(co())
for w in ("one two"):gmatch("^%w+") do print(w) end
for k, v in ("a=1, b=2"):gmatch("(%w+)=(%w+)") do print(k, v) end
for at in ("abc"):gmatch("()") do print(at) end
local next_word = ("x y"):gmatch("%a") print(next_word(), next_word(), next_word(), next_word())

for _, p in {"%", "[", "[a", "[%", "(", ")", "(()", "%b", "%bx", "%f", "%fa", "%1", "(%1)", "%0", "[^", "a)", "(a", "[]", "[^]", "(a)%2"} do
    try(string.find, "abc", p) try(string.gsub, "abc", p, "") try(string.match, "abc", p)
end
try(string.gsub, "abc", "b", "%2") try(string.gsub, "abc", "b", "%x") try(string.gsub, "abc", "b", "%") try(string.gsub, "abc", "b") try(string.gsub, "abc", "b", true)
try(string.gsub, "abc", "b", function() return {} end) try(string.gsub, "abc", "b", function() error("stop") end) try(string.gsub, "abc", "b", {b = true})
try(string.gsub) try(string.gsub, "a") try(string.gsub, "a", "a", "a", "a") try(string.find) try(string.find, "a") try(string.find, "a", "a", {}) try(string.match, "a", nil)
try(string.gmatch) try(string.gmatch, "a") try(string.gmatch, {}, "a") try(string.find, "a", ("(a?)"):rep(33))
try(string.find, ("a"):rep(300), ("a?"):rep(300)) try(string.gsub, 121, 1, "x") try(string.find, 121, 2)
print(#("x"):rep(100000):gsub("x", "yy"), #("x"):rep(20000):gsub("x", function() return "yy" end))
