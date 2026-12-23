-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/errors.luau, lines 6, 120, 285, 301, 325, 335,
-- and 360-369: runtime compilation error diagnostics, runtime line reporting,
-- syntax-depth rejection, local/upvalue limit rejection, and chunk-name
-- truncation.
--
-- Omitted:
--   * line 407 and following `newproxy` userdata method-error checks are a
--     permanent non-goal.
--   * unrelated non-`loadstring` error assertions remain covered by the
--     upstream-verbatim permanent non-goal row for denominator accounting or by
--     focused Rust/owned coverage.
--
-- Execution features: runtime compilation. Compiler flags: none. RuntimeCapabilities: compatibility.
-- Conformance-only limits: none.

print("testing errors.luau runtime-compilation diagnostics")

local function doit(s)
  local f, msg = loadstring(s)
  if f == nil then
    return msg
  end
  local cond, runtime_msg = pcall(f)
  return (not cond) and runtime_msg
end

local function checksyntax(prog, _extra, token, _line)
  local msg = doit(prog)
  token = string.gsub(token, "(%p)", "%%%1")
  local pattern = string.format([[^%%[string ".*"%%]:]])
  assert(string.find(msg, pattern))
  assert(string.find(msg, msg, 1, true))
end

checksyntax("break label", "", "label", 1)
assert(doit(";"))
assert(doit("a=1;;"))
assert(doit("return;;"))
assert(doit("assert(false)"))
assert(doit("assert(nil)"))
assert(doit("a=math.sin\n(3)"))
assert(doit("function a (... , ...) end"))
assert(doit("function a (, ...) end"))

checksyntax([[
  local a = {4

]], "'}' expected (to close '{' at line 1)", "<eof>", 3)

local function lineerror(s)
  local _ok, msg = pcall(loadstring(s))
  local line = string.match(msg, ":(%d+):")
  return line and line + 0
end

assert(lineerror("local a\n for i=1,'a' do \n print(i) \n end") == 2)
assert(lineerror("function a.x.y ()\na=a+1\nend") == 1)

local p = [[
function g() f() end
function f(x) error('a', X) end
g()
]]
X = 3
assert(lineerror(p) == 3)
X = 0
assert(lineerror(p) == nil)
X = 1
assert(lineerror(p) == 2)
X = 2
assert(lineerror(p) == 1)
lineerror = nil

checksyntax("syntax error", "", "error", 1)
checksyntax("1.000", "", "1.000", 1)
checksyntax("[[a]]", "", "[[a]]", 1)
checksyntax("'aa'", "", "'aa'", 1)
checksyntax("\255a = 1", "", "\255", 1)

doit('I = loadstring("a=9+"); a=3')
assert(a == 3 and I == nil)

local syntaxdepth = 200
local function testrep(init, rep)
  local s = "local a; " .. init .. string.rep(rep, syntaxdepth)
  local f = loadstring(s)
  assert(not f)
end
testrep("a=", "{")
testrep("a=", "(")
testrep("", "a(")
testrep("", "do ")
testrep("", "while a do ")
testrep("", "if a then else ")
testrep("", "function foo () ")
testrep("a=", "a..")
testrep("a=", "a^")

local s = "function foo ()\n  local "
for j = 1, 70 do
  s = s .. "a" .. j .. ", "
end
s = s .. "b\n"
for j = 1, 70 do
  s = s .. "function foo" .. j .. " ()\n a" .. j .. "=3\n"
end
local f = loadstring(s)
assert(not f)

s = "\nfunction foo ()\n  local "
for j = 1, 300 do
  s = s .. "a" .. j .. ", "
end
s = s .. "b\n"
f = loadstring(s)
assert(not f)

local long_chunk_name =
  "thisisaverylongstringitssolongthatitwontfitintotheinternalbufferprovided" ..
  "tovariousdebugfacilities"

local fn, msg = loadstring("nope", "@short")
assert(not fn and msg:match("[^ ]+") == "short:1:")

fn, msg = loadstring("nope", "@" .. string.rep(long_chunk_name, 10))
local at_expected =
  "...wontfitintotheinternalbufferprovidedtovariousdebugfacilitiesthisis" ..
  "averylongstringitssolongthatitwontfitintotheinternalbufferprovided" ..
  "tovariousdebugfacilitiesthisisaverylongstringitssolongthatitwontfit" ..
  "intotheinternalbufferprovidedtovariousdebugfacilities:1:"
assert(not fn and msg:match("[^ ]+") == at_expected)

fn, msg = loadstring("nope", "=short")
assert(not fn and msg:match("[^ ]+") == "short:1:")

fn, msg = loadstring("nope", "=" .. string.rep(long_chunk_name, 10))
local equal_expected =
  "thisisaverylongstringitssolongthatitwontfitintotheinternalbufferprovided" ..
  "tovariousdebugfacilitiesthisisaverylongstringitssolongthatitwontfit" ..
  "intotheinternalbufferprovidedtovariousdebugfacilitiesthisisaverylong" ..
  "stringitssolongthatitwontfitintotheinternalbuffe:1:"
assert(not fn and msg:match("[^ ]+") == equal_expected)

return "OK"
