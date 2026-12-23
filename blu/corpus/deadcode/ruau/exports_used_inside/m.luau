local M = {}
function M.internal_helper()
    return 7
end
function M.entry()
    return M.internal_helper()
end
return M
