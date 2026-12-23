--!strict
type P = { a: number }
local outer: P = { a = 1 }
do
    type P = { a: string }
    local inner: P = outer
end
local bad = table[table]
local t: { a: number } = { a = 1 }
local one = t[1]
