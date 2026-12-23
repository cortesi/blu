
        local function f() return "foo", 5 :: never end

        local x, y, z = f()
    