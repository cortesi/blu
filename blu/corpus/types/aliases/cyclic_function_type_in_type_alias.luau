
        type F = () -> F?
        local function f()
            return f
        end

        local g: F = f
    