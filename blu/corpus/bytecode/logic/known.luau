local DEBUG = false
if DEBUG then print("debug") else print("release") end
if not DEBUG then print("on") end
while DEBUG do print("never") end
local function f() if DEBUG then return 1 end return 2 end
