-- Makes the same long string again and again, which fills no memory.
local half = string.rep("x", 100000)
local whole = half .. half
while true do whole = half .. half end
