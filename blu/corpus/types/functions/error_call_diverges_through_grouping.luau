
        --!strict
        local function ungrouped(): never
            error("oops")
        end

        local function grouped(): never
            (error)("oops")
        end

        local function nestedGroups(): never
            ((error))("oops")
        end
    