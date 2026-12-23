--!strict
export type Session = {
    id: string,
    close: (self: Session) -> (),
}
local function open(): Session
    local s: Session
    s = {
        id = "s1",
        close = function(_self: Session) end,
    }
    return s
end
return { open = open }
