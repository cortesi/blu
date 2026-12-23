
        local assert = function(_: number?) end
        local error = function(_: number?) end

        local function assertnotnil(x: number?)
            (assert)(x)
            return x
        end

        local function nestedassert(x: number?)
            ((assert))(x)
            return x
        end

        local function erroronnil(x: number?)
            if not x then
                (error)(x)
            end
            return x
        end

        local function nestederror(x: number?)
            if not x then
                ((error))(x)
            end
            return x
        end
    