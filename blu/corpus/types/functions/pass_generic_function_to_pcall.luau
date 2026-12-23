
        local function identity<T>(t: T)
            return t
        end

        local ok, result = pcall(identity, 42)
    