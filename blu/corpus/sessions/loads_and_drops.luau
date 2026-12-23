-- Loads code again and again, and keeps some of it for a while. What's dropped must make room, and what's kept must still work.
local kept, seed = {}, 7
local function below(n)
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed // 65536 % n + 1
end
for i = 1, 3000 do
    local size = below(6)
    local parts = {}
    for j = 1, size do
        table.insert(parts, `local function f{j}(a) return "text {i} {j} " .. string.rep("x", {j}) .. a end`)
    end
    table.insert(parts, `local t = \{ name = "table {i}", size = {size} } return function() return f{size}(t.name), math.max({i}, t.size), \{ kind = "kind {i}" } end`)
    local make = assert(loadstring(table.concat(parts, "\n"), `=chunk {i}`))
    kept[below(40)] = { i = i, size = size, call = make() }
    local old = kept[below(40)]
    if old then
        local text, most, made = old.call()
        assert(text == `text {old.i} {old.size} {string.rep("x", old.size)}table {old.i}`)
        assert(most == math.max(old.i, old.size) and made.kind == `kind {old.i}`)
        assert(debug.info(old.call, "s") == `chunk {old.i}`)
    end
end

-- Code that's kept takes the script's memory, and it can catch the refusal.
local all = {}
local ok, problem = pcall(function()
    while true do table.insert(all, (loadstring(string.rep("local a = f() ", 150)))) end
end)
assert(not ok and problem == "memory limit exceeded" and #all > 10)
all = nil
assert(loadstring("return 1")() == 1)
return "OK"
