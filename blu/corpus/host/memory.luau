-- The host's answers leave garbage behind, and the last one never fits. It's asked once for each.
local before = asked()
for i = 1, 50 do assert(#many(2000) == 2000) end
print(pcall(many, 100000))
print(asked() - before, #many(3))
