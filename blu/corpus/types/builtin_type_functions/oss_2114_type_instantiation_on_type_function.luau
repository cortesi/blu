
        --!strict

        type function id(t: type): type
            return t
        end

        local function fn<T>(): id<T>
            return nil :: any
        end

        local y = fn<<number>>()
    