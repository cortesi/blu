--!strict
export type T = { read f: () -> number, m: (self: T) -> () }
local t: T = { f = function() return 1 end, m = function(self) end }
return t