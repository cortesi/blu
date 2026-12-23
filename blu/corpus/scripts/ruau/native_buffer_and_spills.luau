-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
--
-- Ruau-owned conformance script.
-- Source: upstream/conformance/native.luau, lines 464-620 (buffer-bounds
-- elimination) and 681-857 (slot-cache, register-spill, and type-guard
-- functions). The function bodies are verbatim except that each inner
-- `assert(is_native())` line is dropped: that assertion only checks native
-- codegen, while the surrounding behavior — buffer reads/writes at exact
-- boundaries, slot-cache limits, forced register spills, closure store/restore,
-- and `type`/`typeof` guards — is interpreter-reachable and asserted at the call
-- sites. The status `print` and the trailing `return "OK"` are local edits.
-- Omitted: only the seven `assert(is_native())` calls (native codegen only).
-- Execution features: none. Compiler flags: none. RuntimeCapabilities: production.
-- Conformance-only limits: none.

print("testing interpreter buffer-bounds and register-spill behavior from native.luau")

local function bufferbounds(zero)
  local b1 = buffer.create(1)
  local b2 = buffer.create(2)
  local b4 = buffer.create(4)
  local b8 = buffer.create(8)
  local b10 = buffer.create(10)

  -- only one valid position and size for a 1 byte buffer
  buffer.writei8(b1, zero + 0, buffer.readi8(b1, zero + 0))
  buffer.writeu8(b1, zero + 0, buffer.readu8(b1, zero + 0))

  -- 2 byte buffer
  buffer.writei8(b2, zero + 0, buffer.readi8(b2, zero + 0))
  buffer.writeu8(b2, zero + 0, buffer.readu8(b2, zero + 0))
  buffer.writei8(b2, zero + 1, buffer.readi8(b2, zero + 1))
  buffer.writeu8(b2, zero + 1, buffer.readu8(b2, zero + 1))
  buffer.writei16(b2, zero + 0, buffer.readi16(b2, zero + 0))
  buffer.writeu16(b2, zero + 0, buffer.readu16(b2, zero + 0))

  -- 4 byte buffer
  buffer.writei8(b4, zero + 0, buffer.readi8(b4, zero + 0))
  buffer.writeu8(b4, zero + 0, buffer.readu8(b4, zero + 0))
  buffer.writei8(b4, zero + 3, buffer.readi8(b4, zero + 3))
  buffer.writeu8(b4, zero + 3, buffer.readu8(b4, zero + 3))
  buffer.writei16(b4, zero + 0, buffer.readi16(b4, zero + 0))
  buffer.writeu16(b4, zero + 0, buffer.readu16(b4, zero + 0))
  buffer.writei16(b4, zero + 2, buffer.readi16(b4, zero + 2))
  buffer.writeu16(b4, zero + 2, buffer.readu16(b4, zero + 2))
  buffer.writei32(b4, zero + 0, buffer.readi32(b4, zero + 0))
  buffer.writeu32(b4, zero + 0, buffer.readu32(b4, zero + 0))
  buffer.writef32(b4, zero + 0, buffer.readf32(b4, zero + 0))

  -- 8 byte buffer
  buffer.writei8(b8, zero + 0, buffer.readi8(b8, zero + 0))
  buffer.writeu8(b8, zero + 0, buffer.readu8(b8, zero + 0))
  buffer.writei8(b8, zero + 7, buffer.readi8(b8, zero + 7))
  buffer.writeu8(b8, zero + 7, buffer.readu8(b8, zero + 7))
  buffer.writei16(b8, zero + 0, buffer.readi16(b8, zero + 0))
  buffer.writeu16(b8, zero + 0, buffer.readu16(b8, zero + 0))
  buffer.writei16(b8, zero + 6, buffer.readi16(b8, zero + 6))
  buffer.writeu16(b8, zero + 6, buffer.readu16(b8, zero + 6))
  buffer.writei32(b8, zero + 0, buffer.readi32(b8, zero + 0))
  buffer.writeu32(b8, zero + 0, buffer.readu32(b8, zero + 0))
  buffer.writef32(b8, zero + 0, buffer.readf32(b8, zero + 0))
  buffer.writei32(b8, zero + 4, buffer.readi32(b8, zero + 4))
  buffer.writeu32(b8, zero + 4, buffer.readu32(b8, zero + 4))
  buffer.writef32(b8, zero + 4, buffer.readf32(b8, zero + 4))
  buffer.writef64(b8, zero + 0, buffer.readf64(b8, zero + 0))

  -- 'any' size buffer
  buffer.writei8(b10, zero + 0, buffer.readi8(b10, zero + 0))
  buffer.writeu8(b10, zero + 0, buffer.readu8(b10, zero + 0))
  buffer.writei8(b10, zero + 9, buffer.readi8(b10, zero + 9))
  buffer.writeu8(b10, zero + 9, buffer.readu8(b10, zero + 9))
  buffer.writei16(b10, zero + 0, buffer.readi16(b10, zero + 0))
  buffer.writeu16(b10, zero + 0, buffer.readu16(b10, zero + 0))
  buffer.writei16(b10, zero + 8, buffer.readi16(b10, zero + 8))
  buffer.writeu16(b10, zero + 8, buffer.readu16(b10, zero + 8))
  buffer.writei32(b10, zero + 0, buffer.readi32(b10, zero + 0))
  buffer.writeu32(b10, zero + 0, buffer.readu32(b10, zero + 0))
  buffer.writef32(b10, zero + 0, buffer.readf32(b10, zero + 0))
  buffer.writei32(b10, zero + 6, buffer.readi32(b10, zero + 6))
  buffer.writeu32(b10, zero + 6, buffer.readu32(b10, zero + 6))
  buffer.writef32(b10, zero + 6, buffer.readf32(b10, zero + 6))
  buffer.writef64(b10, zero + 0, buffer.readf64(b10, zero + 0))
  buffer.writef64(b10, zero + 2, buffer.readf64(b10, zero + 2))
end

bufferbounds(0)

local function bufferboundsmerge1(b12: buffer, a: number, ...)
  local r1 = buffer.readi32(b12, a + 8) + buffer.readi32(b12, a + 4) + buffer.readi32(b12, a + 0)
  assert(r1 == 0)
end

bufferboundsmerge1(buffer.create(12), 0)

-- stress tests for CHECK_BUFFER_LEN constant-offset path at exact buffer boundaries
-- all offsets are constant literals so they hit the constant-offset lowering (not the dynamic path)
local function bufferbounds_const_boundary()
  -- 1-byte ops at exact boundary
  local b1 = buffer.create(1)
  buffer.writei8(b1, 0, 42)
  assert(buffer.readi8(b1, 0) == 42)
  buffer.writeu8(b1, 0, 200)
  assert(buffer.readu8(b1, 0) == 200)

  -- 2-byte ops at exact boundary
  local b2 = buffer.create(2)
  buffer.writei16(b2, 0, 1000)
  assert(buffer.readi16(b2, 0) == 1000)
  buffer.writeu16(b2, 0, 60000)
  assert(buffer.readu16(b2, 0) == 60000)

  -- 4-byte ops at exact boundary: offset 0 in 4-byte buffer
  local b4 = buffer.create(4)
  buffer.writei32(b4, 0, 100000)
  assert(buffer.readi32(b4, 0) == 100000)
  buffer.writeu32(b4, 0, 3000000000)
  assert(buffer.readu32(b4, 0) == 3000000000)
  buffer.writef32(b4, 0, 3.14)
  assert(math.abs(buffer.readf32(b4, 0) - 3.14) < 0.001)

  -- 4-byte ops at end of 8-byte buffer: offset 4 + size 4 == 8
  local b8a = buffer.create(8)
  buffer.writei32(b8a, 4, -999)
  assert(buffer.readi32(b8a, 4) == -999)
  buffer.writef32(b8a, 4, 2.718)
  assert(math.abs(buffer.readf32(b8a, 4) - 2.718) < 0.001)

  -- 8-byte ops at exact boundary: offset 0 in 8-byte buffer
  local b8b = buffer.create(8)
  buffer.writef64(b8b, 0, 1.23456789012345)
  assert(buffer.readf64(b8b, 0) == 1.23456789012345)

  -- 8-byte ops at end of 16-byte buffer: offset 8 + size 8 == 16
  local b16 = buffer.create(16)
  buffer.writef64(b16, 0, 1.0)
  buffer.writef64(b16, 8, 2.0)
  assert(buffer.readf64(b16, 0) == 1.0)
  assert(buffer.readf64(b16, 8) == 2.0)

  -- mixed sizes each at exact boundary of their own buffer
  local b1x = buffer.create(1)
  buffer.writei8(b1x, 0, 77)        -- offset 0 + 1 == 1
  assert(buffer.readi8(b1x, 0) == 77)

  local b9 = buffer.create(9)
  buffer.writei8(b9, 8, 55)         -- offset 8 + 1 == 9
  assert(buffer.readi8(b9, 8) == 55)

  local b15 = buffer.create(15)
  buffer.writef64(b15, 7, 9.99)     -- offset 7 + 8 == 15
  assert(buffer.readf64(b15, 7) == 9.99)
  buffer.writei32(b15, 11, 567890)  -- offset 11 + 4 == 15
  assert(buffer.readi32(b15, 11) == 567890)
  buffer.writei16(b15, 13, 1234)    -- offset 13 + 2 == 15
  assert(buffer.readi16(b15, 13) == 1234)

  -- range merging stress: multiple constant-offset accesses filling buffer exactly
  -- write at offsets 8, 0, 4 (out of order) in a 12-byte buffer to provoke negative minOffset
  local b12 = buffer.create(12)
  buffer.writei32(b12, 8, 30)
  buffer.writei32(b12, 0, 10)
  buffer.writei32(b12, 4, 20)
  assert(buffer.readi32(b12, 0) == 10)
  assert(buffer.readi32(b12, 4) == 20)
  assert(buffer.readi32(b12, 8) == 30)
end

bufferbounds_const_boundary()

local function slotcachelimit1()
  local tbl = {
    f1 = function() return 1 end,
    f2 = function() return 2 end,
    f3 = function() return 3 end,
    f4 = function() return 4 end,
    f5 = function() return 5 end,
    f6 = function() return 6 end,
    f7 = function() return 7 end,
    f8 = function() return 8 end,
    f9 = function() return 9 end,
    f10 = function() return 10 end,
    f11 = function() return 11 end,
    f12 = function() return 12 end,
    f13 = function() return 13 end,
    f14 = function() return 14 end,
    f15 = function() return 15 end,
    f16 = function() return 16 end,
  }

  local lookup = {
    [tbl.f1] = 1,
    [tbl.f2] = 2,
    [tbl.f3] = 3,
    [tbl.f4] = 4,
    [tbl.f5] = 5,
    [tbl.f6] = 6,
    [tbl.f7] = 7,
    [tbl.f8] = 8,
    [tbl.f9] = 9,
    [tbl.f10] = 10,
    [tbl.f11] = 11,
    [tbl.f12] = 12,
    [tbl.f13] = 13,
    [tbl.f14] = 14,
    [tbl.f15] = 15,
    [tbl.f16] = 16,
  }

  return lookup
end

slotcachelimit1()

local function slotcachelimit2(foo, size)
  local c1 = foo(vector.create(size.X, size.Y, size.Z))
  local c2 = foo(vector.create(-size.X, size.Y, size.Z))
  local c3 = foo(vector.create(-size.X, -size.Y, size.Z))
  local c4 = foo(vector.create(-size.X, -size.Y, -size.Z))
  local c5 = foo(vector.create(size.X, -size.Y, -size.Z))
  local c6 = foo(vector.create(size.X, size.Y, -size.Z))
  local c7 = foo(vector.create(size.X, -size.Y, size.Z))
  local c8 = foo(vector.create(-size.X, size.Y, -size.Z))
  local max = vector.create(math.max(c1.X, c2.X, c3.X, c4.X, c5.X, c6.X, c7.X, c8.X), math.max(c1.Y, c2.Y, c3.Y, c4.Y, c5.Y, c6.Y, c7.Y, c8.Y), math.max(c1.Z, c2.Z, c3.Z, c4.Z, c5.Z, c6.Z, c7.Z, c8.Z))
  local min = vector.create(math.min(c1.X, c2.X, c3.X, c4.X, c5.X, c6.X, c7.X, c8.X), math.min(c1.Y, c2.Y, c3.Y, c4.Y, c5.Y, c6.Y, c7.Y, c8.Y), math.min(c1.Z, c2.Z, c3.Z, c4.Z, c5.Z, c6.Z, c7.Z, c8.Z))

  return max - min
end

slotcachelimit2(function(a) return -a end, vector.create(1, 2, 3))

local function forcedregisterspill1(x, y, z)
  local c1, c2, c3, c4, c5, c6, c7, c8, c9, c10 = (x + 1), (x + 2), (x + 3), (x + 4), (x + 5), (x + 6), (x + 7), (x + 8), (x + 9), (x + 10)
  local d1, d2, d3, d4, d5, d6, d7, d8, d9, d10 = (y + 1), (y + 2), (y + 3), (y + 4), (y + 5), (y + 6), (y + 7), (y + 8), (y + 9), (y + 10)
  local e1, e2, e3, e4, e5, e6, e7, e8, e9, e10 = (z * 1), (z * 2), (z * 3), (z * 4), (z * 5), (z * 6), (z * 7), (z * 8), (z * 9), (z * 10)

  -- force store of all those values for a call and then bring all those registers back from VM slot spills
  local t = {
    c1 + c2 + c3 + c4 + c5 + c6 + c7 + c8 + c9 + c10 + (x + 1) + (x + 2) + (x + 3) + (x + 4) + (x + 5) + (x + 6) + (x + 7) + (x + 8) + (x + 9) + (x + 10),
    d1 + d2 + d3 + d4 + d5 + d6 + d7 + d8 + d9 + d10 + (y + 1) + (y + 2) + (y + 3) + (y + 4) + (y + 5) + (y + 6) + (y + 7) + (y + 8) + (y + 9) + (y + 10),
    e1 + e2 + e3 + e4 + e5 + e6 + e7 + e8 + e9 + e10 + (z * 1) + (z * 2) + (z * 3) + (z * 4) + (z * 5) + (z * 6) + (z * 7) + (z * 8) + (z * 9) + (z * 10),
  }

  -- bring them back once more time
  local s1 = c1 + c2 + c3 + c4 + c5 + c6 + c7 + c8 + c9 + c10 + (x + 1) + (x + 2) + (x + 3) + (x + 4) + (x + 5) + (x + 6) + (x + 7) + (x + 8) + (x + 9) + (x + 10)
  local s2 = d1 + d2 + d3 + d4 + d5 + d6 + d7 + d8 + d9 + d10 + (y + 1) + (y + 2) + (y + 3) + (y + 4) + (y + 5) + (y + 6) + (y + 7) + (y + 8) + (y + 9) + (y + 10)
  local s3 = e1 + e2 + e3 + e4 + e5 + e6 + e7 + e8 + e9 + e10 + (z * 1) + (z * 2) + (z * 3) + (z * 4) + (z * 5) + (z * 6) + (z * 7) + (z * 8) + (z * 9) + (z * 10)

  return s1, s2, s3, t
end

do
  local a, b, c, t = forcedregisterspill1(2, 20, 10)
  assert(a == 150 and b == 510 and c == 1100)
  assert(t[1] == 150 and t[2] == 510 and t[3] == 1100)
end

local function splitStoreRestore(x)
  local c1; c1 = function() return 1 + x end
  local c2; c2 = function() return 2 + x end
  local c3; c3 = function() return 3 + x end
  local c4; c4 = function() return 4 + x end
  local c5; c5 = function() return 5 + x end
  local c6; c6 = function() return 6 + x end
  local c7; c7 = function() return 7 + x end
  local c8; c8 = function() return 8 + x end
  local c9; c9 = function() return 9 + x end
  local ca; ca = function() return 10 + x end
  local cb; cb = function() return 11 + x end
  local cc; cc = function() return 12 + x end
  local cd; cd = function() return 13 + x end
  local ce; ce = function() return 14 + x end
  local cf; cf = function() return 15 + x end

  local t = {}

  t.a1 = c1
  t.a2 = c2
  t.a3 = c3
  t.a4 = c4
  t.a5 = c5
  t.a6 = c6
  t.a7 = c7
  t.a8 = c8
  t.a9 = c9
  t.aa = ca
  t.ab = cb
  t.ac = cc
  t.ad = cd
  t.ae = ce
  t.af = cf

  return t
end

assert(splitStoreRestore(2).ad() == 15)

local function guard1(a)
  local c = 0
  if type(a) == "number" then
    c = a * 2
  end
  return c
end

assert(guard1(4) == 8)
assert(guard1({}) == 0)

local function guard2(a)
  local c = 0
  if type(a) ~= "number" then
    c = 4
  end
  return c
end

assert(guard2(4) == 0)
assert(guard2({}) == 4)

local function guard3(a)
  local c = 0
  if typeof(a) == "number" then
    c = a * 2
  end
  return c
end

assert(guard3(4) == 8)
assert(guard3({}) == 0)

local function guard4(a)
  local c = 0
  if typeof(a) ~= "number" then
    c = 4
  end
  return c
end

assert(guard4(4) == 0)
assert(guard4({}) == 4)

return("OK")
