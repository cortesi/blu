export type PublicT = { value: number }
export type UnusedT = { nope: string }
type HelperUsedByPublic = number
type HelperOnlyForUnused = boolean

local function live_helper(): HelperUsedByPublic
    return 1
end

local function dead_helper(): HelperOnlyForUnused
    return true
end

local function test_only_helper()
    return 2
end

local function public_fn(): PublicT
    return { value = live_helper() }
end

local function extra_fn()
    return dead_helper()
end

local function test_only_extra_fn()
    return test_only_helper()
end

return {
    public_fn = public_fn,
    extra_fn = extra_fn,
    test_only_extra_fn = test_only_extra_fn,
}
