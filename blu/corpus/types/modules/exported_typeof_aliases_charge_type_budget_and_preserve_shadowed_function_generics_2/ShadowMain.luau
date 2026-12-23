--!strict
local Dep = require("ShadowDep")
local f: Dep.ShadowFn<string> = function<A, B, C>(x: A, y: B, z: C): (A, B, C)
return x, y, z
end
local id: Dep.ShadowedDefault = function<X>(x: X): X
return x
end
return { f = f, id = id }
