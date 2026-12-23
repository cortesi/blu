
        local function setDefault<K, V>(t: { [K]: V? }): V
            return nil :: any
        end

        local t = {hello = "world"}
        setDefault(t, "green", "42")

        local x = t["h"]

    