
        --!strict
        local function f(...) return ... end
        local g = function(...) return f(...) end
    