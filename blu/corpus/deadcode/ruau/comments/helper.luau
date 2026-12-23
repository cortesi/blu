local function live() return 1 end
local function kept_by_suppressed() return 2 end
return {
    live = live,
    kept_by_suppressed = kept_by_suppressed,
    suppressed_export = live, -- dead-code: allow
}
