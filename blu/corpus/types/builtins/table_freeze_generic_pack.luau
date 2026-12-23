
        local function foo<T...>(...: T...)
            table.freeze(...)
        end
    