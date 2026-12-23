local function none() return end
local function many(a, b) return a, b end
local function swapped(a, b) return b, a end
local function tail(a) return tail(a) end
local function some(a) return a, tail(a) end
local function cut(a) return (tail(a)) end
local function all(...) return ... end
local function captured(a) local b = a return function() b = 1 end, b end
