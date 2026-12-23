
        --!strict
        local function f<T...>(): (T...) end

        f<<(string, number), (true, false)>>()
        