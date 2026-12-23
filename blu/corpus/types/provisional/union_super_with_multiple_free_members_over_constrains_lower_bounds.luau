
        local function f<T, U>(x: T | U, y: T): T
            return y
        end
        local a = f(true, 1)
    