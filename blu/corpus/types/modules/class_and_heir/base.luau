local Base = {}
Base.__index = Base
export type Base = typeof(setmetatable({} :: { name: string }, Base))
function Base.new(name: string): Base
    return setmetatable({ name = name }, Base)
end
function Base.greet(self: Base, times: number): string
    return string.rep(self.name, times)
end
return Base
