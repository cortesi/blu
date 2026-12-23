local Point = {}
Point.x = 1
Point.y = 2
Point.z = 3
function Point.new() return {} end
local list = {}
list[1] = 1
list[2] = 2
local counted = {}
for i = 1, 10 do counted[i] = i end
return Point, list, counted
