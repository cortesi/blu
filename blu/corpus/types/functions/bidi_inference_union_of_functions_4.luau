
        local function f(_: ((string) -> ())?)
        end

        f(function (one)
            local _ = one
        end)
    