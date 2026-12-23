local function used(): number return 10 end
local function unused(): number return 20 end
return {
    used = used,
    unused = unused,
}
