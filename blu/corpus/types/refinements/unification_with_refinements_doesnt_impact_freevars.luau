
        local keys: { unknown } = {}

        local function sorter(a, b): boolean
            if type(a) == "number" and type(b) == "number" then
                return a < b
            end

            return tostring(a) < tostring(b)
        end

        table.sort(keys, sorter)
    