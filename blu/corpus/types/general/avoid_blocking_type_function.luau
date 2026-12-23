
        --!strict
        local function foo(a : string?)
            local b = a or ""
            return b:upper()
        end
    