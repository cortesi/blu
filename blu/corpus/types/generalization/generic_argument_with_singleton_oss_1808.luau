
        local function test<T>(value: false | (T) -> T)
            return value
        end
        test(false)
    