type Event = { kind: "a", value: number } | { kind: "b", label: string }
local M = {}
function M.guard(event: Event): number
    if event.kind == "a" then
        return 1
    elseif event.kind == "b" then
        return 2
    else
        error("strange: " .. tostring(event))
    end
end
function M.starts(event: Event): number
    if event.kind == "a" then
        print("a")
        if event.kind == "a" then return 1 end
        print(event)
    end
    return 2
end
function M.tests(name: string): number
    if type(name) ~= "string" then
        print(name)
        return 1
    end
    return 2
end
function M.short(name: string?): number
    if name == nil then
        local size = if name then #name else 0
        local other = name and #name or 0
        return size + other
    end
    return 2
end
function M.changes(value: number?): number
    value = 1
    if not value then
        print(value)
    end
    return 1
end
function M.elseifs(event: Event): number
    if event.kind == "a" then
        return 1
    elseif event.kind == "b" then
        return 2
    elseif event.kind == "c" then
        return 3
    end
    return 4
end
return M
