
        type DateTime = { date: number }
        type A = setmetatable<{}, { callback: (DateTime) -> () }>

        local x: A = setmetatable({}, {
            callback = function(value)
                print(value.date)
            end,
        })
    