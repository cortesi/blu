-- Functions as values: listeners, pipelines and counters
local function signal()
    local listeners = {}
    local self = {}
    function self.connect(f)
        table.insert(listeners, f)
        return function()
            local at = table.find(listeners, f)
            if at then table.remove(listeners, at) end
        end
    end
    function self.fire(...)
        for _, f in listeners do f(...) end
    end
    return self
end

local function map(list, f)
    local out = {}
    for i, v in list do out[i] = f(v) end
    return out
end

local function filter(list, keep)
    local out = {}
    for _, v in list do
        if keep(v) then table.insert(out, v) end
    end
    return out
end

local function reduce(list, f, first)
    local result = first
    for _, v in list do result = f(result, v) end
    return result
end

local function counter(step)
    local n = 0
    return function()
        n += step
        return n
    end
end

local changed = signal()
local seen, last = 0, nil
local stop = changed.connect(function(value) seen += value end)
changed.connect(function(value, label) last = label or value end)

local numbers = {}
for i = 1, 100 do numbers[i] = i end

local total = 0
for round = 1, 8 do
    local offset = round * 2
    local even = filter(numbers, function(n) return n % 2 == 0 end)
    local moved = map(even, function(n) return n + offset end)
    total += reduce(moved, function(a, b) return a + b end, 0)
    changed.fire(total, "round" .. round)
end
stop()
changed.fire(1)

local tick = counter(3)
for _ = 1, 200 do tick() end
return `{total} {seen} {last} {tick()}`
