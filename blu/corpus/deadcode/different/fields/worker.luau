export type State = {
    live_count: number,
    write_only: number,
    pure_dead: () -> number,
}

export type Handle = {
    live_method: (self: Handle) -> number,
    dead_method: (self: Handle) -> number,
}

local function only_for_dead_method(): number
    return 99
end

local function only_for_dead_field(): number
    return 77
end

local function open(): Handle
    local state: State = {
        live_count = 1,
        write_only = 2,
        pure_dead = only_for_dead_field,
    }
    state.write_only = 3
    return {
        live_method = function(_self: Handle): number
            return state.live_count
        end,
        dead_method = function(_self: Handle): number
            return only_for_dead_method()
        end,
    }
end

return { open = open }
