-- Every function of `bit32`, called directly, and through a table, which takes another way through the VM.
local odd = {0, 1, -1, 2, 31, 32, 0xff, 0x80000000, 0xffffffff, 2^32, 2^40 + 3, -2^31, 3.7, -3.7, 0x12345678, 2^53, 2^63, 2^64, 1e300, -1e300, math.huge, 0/0}

for _, name in {"band", "bnot", "bor", "btest", "bxor", "byteswap", "countlz", "countrz"} do
    for _, n in odd do print(name, n, bit32[name](n)) end
end
for _, n in odd do print(n, bit32.bnot(n), bit32.band(n, 0xff00ff), bit32.bor(n, 6), bit32.bxor(n, -1), bit32.btest(n, 1)) end

for _, name in {"arshift", "lshift", "rshift", "lrotate", "rrotate"} do
    for _, n in {1, 0x80000001, 0x12345678, -1} do
        for _, by in {0, 1, 4, 31, 32, 33, -1, -4, -31, -32, -40, 1.9, 2^40} do print(name, n, by, bit32[name](n, by)) end
    end
end
print(bit32.lshift(1, 31), bit32.lshift(1, 32), bit32.lshift(1, -1), bit32.rshift(256, 4), bit32.rshift(-1, 31), bit32.arshift(-256, 4))

print(bit32.band(), bit32.bor(), bit32.bxor(), bit32.btest(), bit32.band(15, 7, 3), bit32.bor(1, 2, 4, 8), bit32.bxor(1, 2, 3))
print(bit32.extract(0x12345678, 0, 4), bit32.extract(0x12345678, 28, 4), bit32.extract(0x12345678, 4), bit32.extract(-1, 0, 32))
print(bit32.replace(0, 5, 28, 4), bit32.replace(0x12345678, 0xff, 8, 8), bit32.replace(0, 1, 31), bit32.replace(7, 0, 0, 32))
print(bit32.band("0xff", "15"), bit32.lshift("1", "4"))

local function try(f, ...) print(pcall(f, ...)) end
try(bit32.band, 1, {}) try(bit32.bnot) try(bit32.bnot, "x") try(bit32.lshift, 1) try(bit32.lshift, 1, "z") try(bit32.extract, 1, 32)
try(bit32.extract, 1, -1) try(bit32.extract, 1, 0, 0) try(bit32.extract, 1, 31, 2) try(bit32.extract, 1) try(bit32.replace, 1, 2)
try(bit32.replace, 1, 2, 30, 3) try(bit32.countlz, nil) try(bit32.extract, 1, 0, {}) try(bit32.lrotate, 1) try(bit32.btest, false)
