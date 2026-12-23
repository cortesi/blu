--!strict
local Class = {}
Class.__index = Class
export type Class = typeof(setmetatable({} :: { n: number }, Class))
function Class.new(n: number): Class
return setmetatable({ n = n }, Class)
end
return Class