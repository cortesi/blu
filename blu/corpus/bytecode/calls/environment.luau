local env = getfenv()
setfenv(1, env)
local function f() return math.floor(1.5) end
for k, v in next, env do print(k) end
return f
