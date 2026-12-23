
        local function f(t: {x: boolean}?)
            if not t or t.x then
                local foo = t
            end
        end
    