
        type DateTime = { date: number }
        type A = setmetatable<{}, { test: DateTime? }>

        local mt = { test = nil }
        local x: A = setmetatable({}, mt)
    