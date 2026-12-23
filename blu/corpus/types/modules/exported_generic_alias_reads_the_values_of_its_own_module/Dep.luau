--!strict
local template = { name = "x" }
local Stack = {}
Stack.__index = Stack
function helper(x: number): string return tostring(x) end
type Private<T> = { v: T, t: typeof(template) }
export type Table<T> = { v: T, t: typeof(template) }
export type Field<T> = { v: T, t: typeof(template.name) }
export type Global<T> = { v: T, t: typeof(helper) }
export type Inlined<T> = { p: Private<T> }
export type Default<T = typeof(template)> = { v: T }
export type Inner<T> = { v: T, t: typeof(function(value: T) return template, value end) }
export type Stack<T> = typeof(setmetatable({} :: { items: { T } }, Stack))
function Stack.push<T>(self: Stack<T>, item: T)
    table.insert(self.items, item)
end
local function new(): Stack<number>
    return setmetatable({ items = {} :: { number } }, Stack)
end
return { new = new }