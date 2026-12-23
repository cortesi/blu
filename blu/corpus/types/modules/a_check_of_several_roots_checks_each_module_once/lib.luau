--!strict
export type Item = { value: number }
local function make(): Item
 return { value = 1 }
end
return { make = make }