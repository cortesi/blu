
        local function ungrouped(x: number?)
            assert(x)
            return x
        end

        local function assertnotnil(x: number?)
            (assert)(x)
            return x
        end

        local function nested(x: number?)
            ((assert))(x)
            return x
        end
    