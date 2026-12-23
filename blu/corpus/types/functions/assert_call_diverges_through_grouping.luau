
        --!strict
        local function ungrouped(): never
            assert(false)
        end

        local function grouped(): never
            (assert)(false)
        end
    