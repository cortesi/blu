
        local function keyExtractor(item: any, index: number): string
            if typeof(item) == "table" and item.key ~= nil then
                return item.key
            end
            if typeof(item) == "table" and item.id ~= nil then
                return item.id
            end
            return tostring(index)
        end
    