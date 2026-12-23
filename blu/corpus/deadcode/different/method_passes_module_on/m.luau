local M = { a = 1 }
function M:all() local n = 0 for _ in pairs(self) do n += 1 end return n end
return M
