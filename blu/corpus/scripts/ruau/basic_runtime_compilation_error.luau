-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/basic.luau, line 596: `loadstring` parse-error
-- result shape through ordinary vararg/result concatenation.
--
-- Omitted:
--   * line 160 uses `newproxy`, which is generic userdata and a permanent
--     non-goal.
--   * the rest of `basic.luau` is covered by upstream-verbatim passing scripts
--     or focused sibling owned scripts.
--
-- Execution features: runtime compilation. Compiler flags: none. RuntimeCapabilities: compatibility.
-- Conformance-only limits: none.

print("testing basic.luau runtime-compilation error result shape")

local expected_load_error =
  'nil,[string "hello world"]:1: Incomplete statement: expected assignment or ' ..
  "a function call"

local function concat(head, ...)
  if select("#", ...) == 0 then
    return tostring(head)
  else
    return tostring(head) .. "," .. concat(...)
  end
end

assert((function()
  return concat(loadstring("hello world"))
end)() == expected_load_error)

return "OK"
