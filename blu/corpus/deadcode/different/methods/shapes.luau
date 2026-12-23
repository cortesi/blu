local M = {}
function M:side() return 2 end
function M:size() return self:side() * self.sides end
M.sides = 4
function M:color() return "red" end
return M
