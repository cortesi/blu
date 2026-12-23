
        --!strict
        local error = function(_: string) end
        local assert = function(_: boolean) end

        local function withError(): never
            (error)("oops")
        end

        local function withAssert(): never
            (assert)(false)
        end
    