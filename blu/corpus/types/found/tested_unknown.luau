--!strict
local function rest(y: unknown)
    if type(y) == "number" then return end
    if type(y) == "string" then local s: string = y print(s) end
    if type(y) == "table" then print(next(y)) end
    if not y then local z: false? = y print(z) end
    local wrong: string = y
end
local function either(y: unknown)
    if type(y) == "number" or type(y) == "string" then local s: number | string = y print(s) end
    if type(y) == "number" then print(y) else print(y) end
    local wrong: string = y
end
local function parameter<T>(y: T & (number | string))
    if type(y) == "number" then return end
    local s: string = y
    local wrong: number = y
end
