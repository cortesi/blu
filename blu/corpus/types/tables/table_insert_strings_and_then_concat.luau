
        export type Glob = { string }

        local function parseGlob(): Glob
            local lua_parts = {}
            table.insert(lua_parts, "")
            table.insert(lua_parts, "")

            return {
                table.concat(lua_parts)
            }
        end
    