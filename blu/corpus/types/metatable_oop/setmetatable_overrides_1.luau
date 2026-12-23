
        local root = {}
        local mt1 = { __index = { propA = 42 } }
        local mt2 = { __index = { propB = "hmm" } }

        setmetatable(root, mt1)

        local getpropA = root.propA

        setmetatable(root, mt2)

        local getpropB = root.propB
        local ohno = root.propA
    