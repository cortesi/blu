
        type DateTime = { date: number }
        type A = setmetatable<{}, { test: DateTime? }>

        local x: A = setmetatable({}, { test = 42 })
    