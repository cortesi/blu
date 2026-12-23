
        local function f(cond)
            if cond then
                local g = function(x) return x end
                local r1 = g(42)
                local r2 = g("hello")
            end
        end
    