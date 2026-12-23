-- `require`, for hosts that open it. The host says which module a name means, and gives its code. The modules that
-- the host made itself are in `given`.
local resolve, read, given = ...
local error, pcall, type, yield, running, status = error, pcall, type, coroutine.yield, coroutine.running, coroutine.status
local done, loading = {}, {}

-- Whether a load still goes on. Nobody finishes it once its coroutine is dead or the host has started another run.
local function goes_on(load, run)
    return load and load.run == run and (not load.thread or status(load.thread) ~= "dead")
end

function require(...)
    local name = ...
    if type(name) ~= "string" then error("bad argument #1 to 'require' (string expected)") end
    while true do
        local key, run = resolve(name)
        local module = given[key]
        if module ~= nil then return module end
        module = done[key]
        if module ~= nil then return module end
        local load = loading[key]
        if not goes_on(load, run) then
            local body = read(key)
            loading[key] = {thread = running(), run = run}
            local ok, value = pcall(body)
            loading[key] = nil
            if not ok then error(value, 0) end
            if value == nil then value = true end
            done[key] = value
            return value
        end
        local here = running()
        if not here or load.thread == here then error("circular require of module '" .. key .. "'") end
        yield()
    end
end
