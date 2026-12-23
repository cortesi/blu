
        local function ungrouped(x: number?)
            if not x then
                error(x)
            end
            return x
        end

        local function erroronnil(x: number?)
            if not x then
                (error)(x)
            end
            return x
        end

        local function nested(x: number?)
            if not x then
                ((error))(x)
            end
            return x
        end
    