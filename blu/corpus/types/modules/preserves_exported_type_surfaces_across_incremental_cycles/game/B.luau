
                export type btype = { x: number }

                local function bf()
                    local a = require("game/A")
                    local bfl: a.atype = nil
                    return { bfl.x }
                end

                return { mod_b = 2 }
            