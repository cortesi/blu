local object = {}
function object.plain(a) return a end
function object:method(a) return self, a end
function object.deep.er() end
function global() end
object.value = function() end
local field = { run = function() end, function() end }
return function(...) return ... end
