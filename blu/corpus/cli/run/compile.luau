-- Compiling the source takes more than one slice.
local text = string.rep("x = y + 1\n", 2000)
print("starting")
local f = loadstring(text)
print(f and "compiled" or "failed")
