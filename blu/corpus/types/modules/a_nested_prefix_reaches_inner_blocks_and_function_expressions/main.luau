--!strict
do
    local fs = require("fs")
    local function g(): fs.Entry?
        if true then
            local x: fs.Entry? = nil
            return x
        end
        return nil
    end
    local h = function(entry: fs.Entry): string
        return entry.name
    end
    print(g(), h({ name = "a" }))
end
return nil
