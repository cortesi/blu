
        local M = {}
        function M.id<T>(v: T): T
            return v
        end

        local s = M.id({} :: { a: string?, b: string? })
        local w = if true then s.a else nil
        local u = if true then s.a or s.b else nil
        if w ~= nil then
            local x = w
        end
        if u ~= nil then
            local y = u
        end
    