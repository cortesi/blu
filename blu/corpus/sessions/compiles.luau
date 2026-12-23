-- Compiles a long source again and again, and says how often it got that far. `loadstring` can fail, but a script can't go on for free.
local source = string.rep("x = y + 1\n", 2000)
local ok, f, why
for i = 1, rounds do
    ok, f, why = pcall(loadstring, source)
    print(f and "compiled" or why)
end
return rounds
