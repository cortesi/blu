--!strict
local html = require("report/html")
type function Make(ty)
    return types.newtable({ [types.singleton("value")] = ty })
end
export type function Wrap(ty) return Make(ty) end
return { render = html.render }
