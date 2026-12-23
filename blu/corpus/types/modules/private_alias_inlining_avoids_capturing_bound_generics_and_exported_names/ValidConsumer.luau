--!strict
local Dep = require("Dep")
local fn_h: Dep.MakeFn<number> = function<U>(value: U): number
return 1
end
local typeof_h: Dep.MakeTypeof<boolean> = function<U>(value: U): boolean
return true
end
local pack_h: Dep.MakePack<number, string> = function<U...>(...: U...): (number, string)
return 1, "ok"
end
local shared_h: Dep.ShadowedShared<boolean> = function<X>(x: X, u: boolean): number
return 42
end
local applied_h: Dep.AppliedShared<boolean> = function<X>(x: X): number
return 7
end
local a: number = fn_h("hello")
local b: boolean = typeof_h(123)
local c: number, d: string = pack_h(true, false)
local e: number = shared_h("arg", true)
local f: number = applied_h("arg")
return { a = a, b = b, c = c, d = d, e = e, f = f }
