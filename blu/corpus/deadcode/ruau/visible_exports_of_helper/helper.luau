local function used() return 1 end
local function only_for_undeclared() return 2 end
return { used = used, only_for_undeclared = only_for_undeclared }
