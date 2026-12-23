local function exposed(): number return 1 end
local function dead_sub_fn(): number return 2 end
return {
    exposed = exposed,
    dead_sub_fn = dead_sub_fn,
}
