
--!nonstrict
local MagicMock = {}
MagicMock.is = require("game/isAMagicMock")

function MagicMock.is(value)
    return false
end
    