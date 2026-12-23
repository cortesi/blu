-- dead-code: allow-file unused_export_type: schema definitions
type UsedByExported = { id: number }
type TrulyUnusedLocalType = { nope: boolean }
export type SchemaRecord = { item: UsedByExported }

local function dead_helper()
    return 1
end

local function go()
    return 2
end

return { go = go }
