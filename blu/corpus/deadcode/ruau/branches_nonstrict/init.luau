--!nonstrict
local function impossible_falsy(name: string): number
    if not name then
        local _ = name
        return 0
    end
    return #name
end

return { impossible_falsy = impossible_falsy }
