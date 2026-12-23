
        local World : { [number]: { PlayerData: { Settings: { Audio: {} & Folder } } } }

        local function Spread(Id: number)
            local Ownership = World[Id]
            assert(Ownership)
            return Ownership
        end
    