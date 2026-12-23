local function error(message) print(message) end
local function check(x: number)
    if x > 1 then
        error("large")
        print("goes on")
    end
    while true do
        if x > 2 then break else continue end
        print("never")
    end
end
return { check = check }
