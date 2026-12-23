function wrapper<A...>(f: (A...) -> number, ...: A...)
end
local test2 = require("game/FunctionSource")
return wrapper(test2, 1, "")