--!strict
local function field(a) return a.x end
for x in field do print(x) end
local function step(state: number, last: number?): number? return if last then nil else state end
for x in step do print(x) end
for x in step, 3 do print(x) end
for x in function(): number? return nil end do print(x) end
