
        type DateTime = { date: number }
        type A = setmetatable<{ value: DateTime? }, { test: DateTime? }>

        local x: A = setmetatable({ value = nil }, { test = nil })
    