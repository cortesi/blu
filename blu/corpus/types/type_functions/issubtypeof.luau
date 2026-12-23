
        type function checksubtype(a, b)
            if not a:issubtypeof(b) then
                error("Not a subtype!")
            end
            return a
        end

        local x: checksubtype<nil, nil>                          -- T
        local y: checksubtype<nil, string?>                      -- T
        local z: checksubtype<"Hello", string>                   -- T
        local x1: checksubtype<add<number, number>, number | vector> -- T
        local w: checksubtype<string | vector | number, number>  -- F
        local a: checksubtype<boolean, number>                   -- F
        local b: checksubtype<false, nil>                        -- F
    