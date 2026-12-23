-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/native.luau, lines 4-300 (verbatim test bodies;
-- only the status `print` line and the trailing `return "OK"` are local edits).
-- Upstream native.luau verifies the native code generator; these cases are
-- fuzzer-discovered regressions that exercise ordinary interpreter and
-- bytecode-compiler robustness (control flow, varargs, error handling,
-- discarded-value side effects) and pass identically under Ruau's interpreter.
-- Omitted from the upstream file: every is_native()-asserting function (native
-- codegen only). Their interpreter-reachable behavior lives in sibling owned
-- scripts (native_codegen_invariants.luau, native_buffer_and_spills.luau); the
-- now-drained upstream native.luau is pruned from the export (A8).
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing interpreter robustness on native.luau fuzz regressions")
assert((function(x, y)
  -- trigger a linear sequence
  local t1 = x + 2
  local t2 = x - 7

  local a = x * 10
  local b = a + 1
  a = y -- update 'a' version
  local t = {} -- call to allocate table forces a spill
  local c = x * 10
  return c, b, t, t1, t2
end)(5, 10) == 50)

assert((function(x)
  local oops -- split to prevent inlining
  function oops()
  end

  -- x is checked to be a number here; we can not execute a reentry from oops() because optimizer assumes this holds until return
  local y = math.abs(x)
  oops()
  return y * x
end)("42") == 1764)

local function fuzzfail1(...)
  repeat
    _ = nil
  until not {}
  for _ in ... do
    for l0=_,_ do
    end
    return
  end
end

local function fuzzfail2()
  local _
  do
    repeat
      _ = typeof(_),{_=_,}
      _ = _(_._)
    until _
  end
end

assert(pcall(fuzzfail2) == false)

local function fuzzfail3()
  function _(...)
    _({_,_,true,},{...,},_,not _)
  end
  _()
end

assert(pcall(fuzzfail3) == false)

local function fuzzfail4()
  local _ = setmetatable({},setmetatable({_=_,},_))
  return _(_:_())
end

assert(pcall(fuzzfail4) == false)

local function fuzzfail5()
  local _ = bit32.band
  _(_(_,0),_)
  _(_,_)
end

assert(pcall(fuzzfail5) == false)

local function fuzzfail6(_)
  return bit32.extract(_,671088640,_)
end

assert(pcall(fuzzfail6, 1) == false)

local function fuzzfail7(_)
  return bit32.extract(_,_,671088640)
end

assert(pcall(fuzzfail7, 1) == false)

local function fuzzfail8(...)
  local _ = _,_
  _.n0,_,_,_,_,_,_,_,_._,_,_,_[...],_,_,_ = nil
  _,n0,_,_,_,_,_,_,_,_,l0,_,_,_,_ = nil
  function _()
  end
  _._,_,_,_,_,_,_,_,_,_,_[...],_,n0[l0],_ = nil
  _[...],_,_,_,_,_,_,_,_()[_],_,_,_,_,_ = _(),...
end

assert(pcall(fuzzfail8) == false)

local function fuzzfail9()
  local _ = bit32.bor
  local x = _(_(_,_),_(_,_),_(-16834560,_),_(_(- _,-2130706432)),- _),_(_(_,_),_(-16834560,-2130706432))
end

assert(pcall(fuzzfail9) == false)

local function fuzzfail10()
  local _
  _ = false,if _ then _ else _
  _ = not _
  l0,_[l0] = not _
end

assert(pcall(fuzzfail10) == false)

local function fuzzfail11(x, ...)
  return bit32.arshift(bit32.bnot(x),(...))
end

assert(fuzzfail11(0xffff0000, 8) == 0xff)

local function fuzzfail12()
  _,_,_,_,_,_,_,_ = not _, not _, not _, not _, not _, not _, not _, not _
end

assert(pcall(fuzzfail12) == true)

local function fuzzfail13()
  _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_ = not _, not _, not _, not _, not _, not _, not _, not _, not _, not _, not _, not _, not _, not _, not _, not _
end

assert(pcall(fuzzfail13) == true)

local function fuzzfail14()
  for l0=771751936,_ do
    for l0=771751936,0 do
      while 538970624 do
      end
    end
  end
end

assert(pcall(fuzzfail14) == false)

local function fuzzfail15()
  local a
  if a then
    repeat until a
  else
    local b = `{a}`
    a = nil
  end
end

assert(pcall(fuzzfail15) == true)

local function fuzzfail16()
  _ = {[{[2]=77,_=_,[2]=_,}]=not _,}
  _ = {77,[2]=11008,[2]=_,[0]=_,}
end

assert(pcall(fuzzfail16) == true)

local function fuzzfail17()
  return bit32.extract(1293942816,1293942816)
end

assert(pcall(fuzzfail17) == false)

local function fuzzfail18()
  return bit32.extract(7890276,0)
end

assert(pcall(fuzzfail18) == true)
assert(fuzzfail18() == 0)

local function fuzzfail19()
  local _ = 2
  _ += _
  _ = _,_ >= _,{_ >= _,_ >= _,_(),}

  local _ = 2
  do
    _ = assert({n0=_,_,n0=_,}),{_={_[_()],},_,}
  end
end

assert(pcall(fuzzfail19) == false)

local function fuzzfail20()
  assert(true)
  assert(false,(_),true)
  _ = nil
end

assert(pcall(fuzzfail20) == false)

local function fuzzfail21(...)
  local _ = assert,_
  if _ then else return _ / _ end
  _(_)
  _(_,_)
  assert(...,_)
  _((not _),_)
  _(true,_ / _)
  _(_,_())
  return _
end

assert(pcall(fuzzfail21) == false)

local function fuzzfail22(...)
  local _ = {false,},true,...,l0
  while _ do
  _ = true,{unpack(0,_),},l0
  _.n126 = nil
  _ = {not _,_=not _,n0=_,_,n0=not _,},_ < _
  return _ > _
  end
  return `""`
end

assert(pcall(fuzzfail22) == false)

local function fuzzfail23(...)
  local _ = {false,},_,...,l0
  while _ do
  _ = true,{unpack(_),},l0
  _ = {{[_]=nil,_=not _,_,true,_=nil,},not _,not _,_,bxor=- _,}
  do end
  break
  end
  do end
  local _ = _,true
  do end
  local _ = _,true
end

assert(pcall(fuzzfail23) == false)

local function fuzzfail24(...)
  local _ = l4
  repeat
  local function l0()
  end
  until (...)[_][_]:n16((_),_,l4,bit32.btest(0,_,_,_) / bit32.btest(0,_,_,_)(_,_,_,0,((_)),_))
  do end
end

assert(pcall(fuzzfail24) == false)

local function fuzzfail25(...)
  local _ = fill
  while {[_ + _]={[bit32.bxor(65535,65535,_)]=bit32.bxor(-1610607103,65535,65535,_),},_=bit32.bxor(-1610607103,65535,65535,_),[538973697]=_,[_]=_,} do
  end
end

assert(pcall(fuzzfail25) == false)

local function fuzzfail26(...)
  local loops = 10
  for l0 in pcall,function<A...>(...):any
      for _ in xpcall,_,_,_ do
      end
      function _():any
      end
      l0,l0._G,l0 = _,_
    end do
    function _<Q...>():any
      l0,l0 = 0,{}
      _()
    end

    loops -= 1
    if loops == 0 then break end
  end
  return true
end

assert(pcall(fuzzfail26))

local function fuzzfail27(...)
  for _ = 1,67 do
    assert(_, _ .. _ or _, {x=_ .. _ // _ .. _ or _ .. _,})
  end
end

assert(pcall(fuzzfail27))

local function fuzzfail28(...)
  _,_.n0,_,_,_[_ // _],_[_ + _ % _],_,_,_,_,l255,_,_,_,_,_,_,_,_,_[_],_,_,_ = table.insert("")
  _,_.n0,_,_,_[_ // _],_[_ + _ % _],_,_,_,_,l255,_,_,_,_,_,_,_,_,_[_],_,_,_ = table.insert("")
end

assert(pcall(fuzzfail28) == false)

local function fuzzfail29(...)
  return (vector.create(335572085, 4, 5) // 2) == ...
end

assert(fuzzfail29() == false)

return "OK"
