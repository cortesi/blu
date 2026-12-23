-- Needs a module that's long to compile.
local ok, why = pcall(require, "long")
print(ok, why)
return ok
