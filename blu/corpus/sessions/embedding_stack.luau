local dep = require("./lib/dep")
local base = require("@shared/base")
print("running")
return host.scale(dep + base)
