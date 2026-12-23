
        --!strict
        local t: any = {"hello", "world"}
        if type(t) == "table" and next(t) then
            local foo, bar = next(t)
            local _ = foo
            local _ = bar
        end
    