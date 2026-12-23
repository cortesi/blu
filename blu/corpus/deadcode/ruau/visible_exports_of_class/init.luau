local M = {}
M.__index = M
function M.public_fn()
    return setmetatable({}, M)
end
function M.dynamic_extra()
    return 42
end
return M
