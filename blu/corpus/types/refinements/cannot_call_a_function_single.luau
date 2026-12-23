
        local function invokeDisconnect(d: unknown)
            if type(d) == "function" then
                d()
            end
        end
    