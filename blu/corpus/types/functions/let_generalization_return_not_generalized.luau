
        local f = function()
            return function(x) return x end
        end
        local g = f()
        local r1 = g(42)
        local r2 = g("hello")
    