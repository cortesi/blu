local direct = require('./direct')
local mutated = require('./mutated')
return { go = function() return direct.live() + mutated.live() end }
