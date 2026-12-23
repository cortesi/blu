local it = setmetatable({}, {__iter = function(self) local i = 0 return function() i += 1 if i < 4 then return i, i * 2 end end end})
for a, b in it do print(a, b) end
for k, v in setmetatable({5, 6}, {__iter = function(t) return next, t end}) do print(k, v) end
local c = setmetatable({}, {__call = function(self, s, i) i = (i or 0) + 1 if i < 3 then return i end end}) for i in c do print("call", i) end
print(pcall(function() for x in setmetatable({}, {__iter = function() return 5 end}) do end end)) print(pcall(function() for x in setmetatable({}, {__iter = function() error("iter") end}) do end end))
local proxy = setmetatable({}, {__index = function(_, i) if i <= 3 then return i * 10 end end}) for i, v in ipairs(proxy) do print(i, v) end print("done")
for k, v in setmetatable({1, 2}, {}) do print(k, v) end
local m = setmetatable({}, {__mode = "k", __index = {z = 1}}) for k in m do print("no") end print(m.z)
