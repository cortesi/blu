-- The loop does nothing, but what follows it still runs.
local function f(a, b)
    for i = 1, 2 do
        if a then
            while true do break end
            print("first")
        elseif b then
            while true do break end
            print("second")
        end
    end
end
