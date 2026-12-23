
function f() return 1; end
function g() return 2; end
local x = false
(x and f or g)()
