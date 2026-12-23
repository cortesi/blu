local function live_leaf()
    return 42
end

local function live_entry()
    return live_leaf()
end

local function dead_chain_leaf()
    return 1
end

local function dead_chain_mid()
    return dead_chain_leaf()
end

local cycle_b: (number) -> number

local function cycle_a(n: number): number
    if n <= 0 then return 0 end
    return cycle_b(n - 1)
end

cycle_b = function(n: number): number
    if n <= 0 then return 0 end
    return cycle_a(n - 1)
end

return { live = live_entry }
