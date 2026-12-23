-- One user of many. Some never stop, some fill the memory, and some fail.
local me = whoami()
local n = tonumber(string.sub(me, 5))
if n % 10 == 3 then while true do end end
if n % 10 == 5 then local t = {} while true do t[#t + 1] = string.rep("x", 50000) .. #t end end
if n % 10 == 7 then error("no luck for " .. me) end
seen = (seen or 0) + 1
local total = 0
for i = 1, 1000 + n do total += i end
return me, seen, total
