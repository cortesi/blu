--!strict
v += 1
local function f(u: {n: number}?)
    u.n += 1
end
local s = "a"
s += true
for i = 1, 2 do
    type T = Nope
end
local t: {a: number} = {a = 1}
t.b += 1
local n = 1
n[1] += 1
local yes: boolean = true
local no: boolean = false
yes += no
local r: {read x: number} = {x = 1}
r.x += 1
