--!strict
-- Functions that take themselves.
local function w(x) return x(x) end
local y = w(w)
local function t(f) return function(x) return f(f(x)) end end
local z = t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t(t))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))
