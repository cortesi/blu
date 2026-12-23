-- Ruau-owned conformance script.
-- Source: original Ruau coverage for coroutine bodies driven by the async root
-- driver. The scheduling fairness property is covered by the Rust pool test;
-- this script pins the VM-visible coroutine.resume semantics that must remain
-- unchanged when a coroutine body is internally preempted and resumed.
--
-- Omitted:
--   * Scheduler interleaving is not observable in Luau source; the Rust
--     `coroutine_body_preemption_lets_a_sibling_run_on_the_same_lane` regression
--     covers that worker-fairness property directly.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: quantum = 25.

print("testing preemptible coroutine resume semantics")

local function worker(n)
    local total = 0
    for i = 1, n do
        total += i
    end
    return total, coroutine.status(coroutine.running())
end

local co = coroutine.create(worker)
assert(coroutine.status(co) == "suspended")

local ok, total, status = coroutine.resume(co, 2500)
assert(ok == true)
assert(total == (2500 * 2501) / 2)
assert(status == "running")
assert(coroutine.status(co) == "dead")

return "OK"
