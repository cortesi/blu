
local function f<D, L>(data: D & {}, index: L | "Test"): index<D, L>
    return data[index]
end

local test = f :: test<typeof(f)>
type function test(t: type) return t end
    