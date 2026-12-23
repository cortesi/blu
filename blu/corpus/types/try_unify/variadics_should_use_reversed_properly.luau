
        --!strict
        local function f<T>(...: T): ...T
            return ...
        end

        local x: string = f(1)
    