-- A service can also be a module, and scripts share it.
local shop = require("host/shop")
print(shop.halve(8), shop == require("host/shop"), shop.who())
print(pcall(function() shop.halve = nil end))
print(pcall(require, "host/other"))
