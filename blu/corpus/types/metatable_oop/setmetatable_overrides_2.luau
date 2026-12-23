
        type MT1 = { __index: { propA: number } }
        type MT2 = { __index: { propB: string } }

        local root: setmetatable<setmetatable<{ Name: string }, MT1>, MT2>

        local getpropB = root.propB
        local ohno = root.propA
    