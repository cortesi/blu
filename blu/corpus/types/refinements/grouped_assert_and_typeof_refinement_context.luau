
        --!strict

        local x = {} :: unknown
        local y = {} :: unknown

        if typeof(x) == "table" then
            (assert)(typeof(x.transform) == "function")
        end

        if typeof(y) == "table" then
            ((assert))(typeof(y.transform) == "function")
        end
    