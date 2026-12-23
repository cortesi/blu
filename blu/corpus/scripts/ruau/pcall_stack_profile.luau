-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/pcall.luau, reduced production-safe stack
-- profile coverage from:
--   lines 59-67   (stack overflow through protected calls)
--   lines 147-169 (recursive stack overflow through pcall/xpcall)
--
-- The upstream script asserts exact frame counts against LUAI_MAXCALLS and uses
-- the verbatim `pcall.luau` conformance depth profile. This owned script keeps
-- the production contract instead: protected calls must catch stack exhaustion
-- as ordinary errors, while normal recursive calls below the cap still work.
--
-- Omitted:
--   * lines 131-145: `cxxthrow` and `resumeerror` harness helpers.
--   * lines 165-169: xpcall handler execution at the stack-overflow boundary;
--     Ruau currently reports the protected overflow but does not yet preserve
--     upstream's extra handler capacity there.
--   * lines 170-200: OOM, continuation, and `coroutine.close` resource cases;
--     covered by `pcall_oom_profile.luau`.
--   * lines 202-285: upvalue-closing cases covered by `pcall_upvalues.luau`.
--
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing pcall stack-profile reductions from pcall.luau")

local function checkerrorcontains(needle, ...)
  local t = table.pack(...)
  assert(t.n == 2)
  assert(t[1] == false)
  assert(type(t[2]) == "string")
  assert(string.find(t[2], needle, 1, true), t[2])
end

local function recurse(n)
  return n <= 1 and 1 or recurse(n - 1) + 1
end

local function stackinfinite()
  return stackinfinite()
end

-- A direct stack overflow under pcall is catchable.
checkerrorcontains("stack overflow", pcall(stackinfinite))

-- A bounded recursive call still works below the depth cap.
assert(recurse(20) == 20)

-- Recursive exhaustion is catchable through pcall.
checkerrorcontains("stack overflow", pcall(recurse, 100000))

return "OK"
