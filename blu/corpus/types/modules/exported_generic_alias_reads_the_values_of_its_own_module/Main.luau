--!strict
local first = 5
local second = 's'
local third = true
local Dep = require('Dep')
do
local a: Dep.Table<number> = { v = 1, t = { name = 'ok' } }
end
do
local a: Dep.Field<number> = { v = 1, t = 'ok' }
end
do
local a: Dep.Global<number> = { v = 1, t = function(x: number): string return '' end }
end
do
local a: Dep.Inlined<number> = { p = { v = 1, t = { name = 'ok' } } }
end
do
local a: Dep.Default = { v = { name = 'ok' } }
end
do
local function run(a: Dep.Inner<number>): (string, number)
local t, v = a.t(1)
 return t.name, v
 end
end
do
local s: Dep.Stack<number> = Dep.new()
s:push(1)
local n: number = s.items[1]
end
do
local a: Dep.Table<number> = { v = 1, t = 5 }
end
do
local a: Dep.Field<number> = { v = 1, t = 5 }
end
do
local a: Dep.Global<number> = { v = 1, t = 5 }
end
do
local a: Dep.Inlined<number> = { p = { v = 1, t = 5 } }
end
do
local a: Dep.Default = { v = 5 }
end
do
local function run(a: Dep.Table<number>) a.t.other = 1 end
end
do
local s: Dep.Stack<number> = Dep.new()
s:push('a')
end
do
local s: Dep.Stack<number> = Dep.new()
local n: string = s.items[1]
end
return first, second, third