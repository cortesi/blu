
        local function call<T>(fn: (T) -> T, value: T)
            return fn(value)
        end

        local result = call(function(x: number)
            return x + 1
        end, 1)
    