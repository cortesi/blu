
        type DateTime = { date: number }
        type A = setmetatable<{}, { test: DateTime? }>

        local function consume(_: A) end
        consume(setmetatable({}, { test = nil }))

        local assigned: A
        assigned = setmetatable({}, { test = nil })

        local function make(): A
            return setmetatable({}, { test = nil })
        end
    