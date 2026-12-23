type State = {
    live_count: number,
    write_only: number,
}

type Handle = {
    live_method: (self: Handle) -> number,
    dead_method: (self: Handle) -> number,
}

local function open(name: string): Handle
    local state: State = {
        live_count = 1,
        -- dead-code: allow
        write_only = 2,
    }
    -- dead-code: allow
    if not name then
        return {
            live_method = function(_self: Handle): number return #name end,
            -- dead-code: allow
            dead_method = function(_self: Handle): number return 0 end,
        }
    end
    return {
        live_method = function(_self: Handle): number
            return state.live_count
        end,
        -- dead-code: allow
        dead_method = function(_self: Handle): number
            return 99
        end,
    }
end

return { open = open }
