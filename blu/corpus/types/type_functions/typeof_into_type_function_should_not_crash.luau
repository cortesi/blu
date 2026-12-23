
        type function identity(t: type)
            return t
        end

        type func<parameters...> = typeof(function(...: parameters...) end)
        local whomp: <T>(arg1: T) -> identity<T>
        whomp(function(...) end :: func<any>)
    