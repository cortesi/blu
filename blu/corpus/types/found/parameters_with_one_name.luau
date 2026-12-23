--!strict
local function outer<T>(x: T)
    local function inner<T>(y: T): T
        local z: T = x
        return if y == z then y else z
    end
    local function fine<T>(y: T): T return y end
    return inner, fine(x)
end
return outer
