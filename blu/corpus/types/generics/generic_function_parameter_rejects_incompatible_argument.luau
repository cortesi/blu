
        local function call<T>(fn: (T) -> T)
            fn(nil)
        end

        call(function(x: number)
            return x + 1
        end)
    