--!strict
local function freeze(value: unknown)
    if type(value) == "table" then return table.freeze(value) end
    return table.freeze(value)
end
print(freeze(1))
