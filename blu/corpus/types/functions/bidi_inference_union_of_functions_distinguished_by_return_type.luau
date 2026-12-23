
        local function useEffect(callback: (() -> ()) | (() -> () -> ()), deps: {any}?): ()
        end

        useEffect(function()
            return function()
            end
        end)
    