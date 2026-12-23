local function one(a) if a then print(a) end end
local function two(a) if a then print(a) else print(1) end end
local function three(a) if a then a = 1 else a.x = 2 end end
local function four(a) if a then return 1 else return 2 end end
local function five(a) if a then return 1 elseif a == nil then return 2 end return 3 end
local function six(a) if a then for i = 1, 2 do print(i) end end end
