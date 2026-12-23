local helper = require("./helper")
-- dead-code: allow
local function suppressed_local()
    return helper.kept_by_suppressed()
end

-- lint: allow dead-code
local function also_suppressed()
    return 1
end

local function small_dead()
    return 1
end

local function big_dead()
    local a = 1
    local b = 2
    local c = 3
    local d = 4
    return a + b + c + d
end

return { ok = helper.live }
