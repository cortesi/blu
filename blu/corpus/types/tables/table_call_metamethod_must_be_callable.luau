
        local a = setmetatable({}, {
            __call = 123,
        })

        local foo = a()
    