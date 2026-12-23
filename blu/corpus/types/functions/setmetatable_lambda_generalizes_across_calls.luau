
        local a = setmetatable({}, {
            __call = function(self, x) return x end,
        })
        local r1 = a(42)
        local r2 = a("hello")
    