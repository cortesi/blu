
        local function unwrap<T>(a: T?): T
            if a == nil then
                error("Unexpected nil!")
            end
            return a
        end

        local b = unwrap(42)
        local c = unwrap(true)
    