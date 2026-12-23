local M = {}
function M.live() return 1 end
function M.test_only() return 2 end
M.dead = function() return 3 end
return M
