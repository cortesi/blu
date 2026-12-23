-- This file is part of Ruau's VM conformance suite.
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/tables.luau, lines 652-664:
-- sparse array boundary invariant maintenance across many hole patterns.
--
-- Omitted:
--   * The upstream-verbatim file deletes non-preserved lowercase globals from
--     _G earlier, including bit32, and later relies on upstream import caching
--     to keep bit32.extract available. Ruau's fenv compatibility profile
--     deliberately treats import-cache invalidation as a separate policy/VM
--     obligation, so this owned reduction binds bit32 explicitly and preserves
--     the table behavior under test.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: CONFORMANCE_TABLES_SPARSE_BOUNDARY_GAS.

print("testing sparse table boundary invariants from tables.luau")

local bit32 = bit32

local function obscuredalloc()
    return {}
end

local bits = 16

for i = 1, 2 ^ bits - 1 do
    local t1 = obscuredalloc()

    for k = 1, bits do
        t1[k] = if bit32.extract(i, k - 1) == 1 then true else nil
    end
end

return "OK"
