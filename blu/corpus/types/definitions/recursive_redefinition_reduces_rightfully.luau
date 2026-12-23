
        local t: {[string]: string} = {}

        local function f()
            t = t
        end

        t = t
    