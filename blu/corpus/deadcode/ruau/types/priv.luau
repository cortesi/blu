type DeadLocalType = string
type UsedLocalType = number
export type UsedExported = { value: UsedLocalType }
export type DeadExported = { unused: boolean }
local function run(): UsedExported
    return { value = 1 }
end
return { run = run }
