-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/gc.luau, lines 200-241: GC robustness while the
-- upstream conformance harness toggles `setblockallocations`.
--
-- Ruau exposes `setblockallocations` only as a conformance harness shim. The
-- VM's collector allocation-failure recovery is covered by Rust-side fault
-- injection; this script preserves the upstream behavioral contract that these
-- GC shrink/cleanup blocks complete without corrupting weak tables, strings, or
-- suspended-thread stacks.
--
-- Omitted: none beyond the named upstream range.
-- Execution features: harness mode. Compiler flags: none. RuntimeCapabilities: harness-only.
-- Conformance-only limits: none.

print('testing GC setblockallocations robustness from gc.luau')

-- shrinking a table should be robust against an OOM
do
    local count = 100000
    local extra = 1000
    local a = {}
    setmetatable(a, {__mode = 'ks'})

    -- items to be collected
    for i = 1,count do a[{}] = i end

    -- items that will still be reachable
    for i = 1,extra do a[tostring(i)] = {} end

    setblockallocations(true)
    collectgarbage()
    setblockallocations(false)

    for k,v in a do assert(type(k) == "string") end
end

-- shrinking strings should be robust against an OOM
do
    local count = 100000
    local a = {}

    for i = 1,count do a[tostring(count)] = i end
    table.clear(a);

    setblockallocations(true)
    collectgarbage()
    setblockallocations(false)
end

-- shrinking thread stacks should be robust against an OOM
do
    local function recurse(n, ...) return n <= 1 and (1 + #{...}) or recurse(n-1, table.unpack(table.create(4000, 1))) + 1 end
    recurse(100)

    setblockallocations(true)
    collectgarbage()
    setblockallocations(false)
end

return "OK"
