type Event = { kind: "a", value: number } | { kind: "b", label: string }

local function classify(ev: Event): number
    if ev.kind == "a" then
        return ev.value
    elseif ev.kind == "b" then
        return #ev.label
    else
        local _ = ev
        return 3
    end
end

local function impossible_falsy(name: string): number
    if not name then
        local _ = name
        return 0
    end
    return #name
end

return { classify = classify, impossible_falsy = impossible_falsy }
