-- `buffer`.
local function try(f, ...) print(pcall(f, ...)) end
local function hex(b) return (buffer.tostring(b):gsub(".", function(c) return ("%02x"):format(c:byte()) end)) end
local kinds = {"i8", "u8", "i16", "u16", "i32", "u32", "f32", "f64"}
for _, kind in kinds do
    for _, n in {0, 1, -1, 127, 200, -300, 65535, 2^31, 2^32 + 5, -2^40, 3.99, -3.99, 1e300, math.huge, 0/0, "12"} do
        local b = buffer.create(12)
        buffer["write" .. kind](b, 3, n) print(kind, n, hex(b), buffer["read" .. kind](b, 3))
    end
    try(buffer["read" .. kind], buffer.create(4), 4) try(buffer["read" .. kind], buffer.create(4), -1) try(buffer["write" .. kind], buffer.create(8), 8, 1) try(buffer["write" .. kind], buffer.create(8), 0) try(buffer["read" .. kind]) try(buffer["read" .. kind], buffer.create(9))
end
local b = buffer.create(16) for i = 0, 15 do buffer.writeu8(b, i, i * 17) end
print(hex(b), buffer.len(b), typeof(b), type(b), b == b, b == buffer.create(16))
buffer.copy(b, 0, b, 4, 8) print(hex(b)) buffer.copy(b, 6, b, 2, 8) print(hex(b)) local c = buffer.create(4) buffer.copy(c, 1, b, 13) print(hex(c)) buffer.copy(c, 0, b, 15, 1) print(hex(c)) buffer.copy(c, 4, b, 16) print(hex(c))
buffer.fill(b, 2, 255, 3) print(hex(b)) buffer.fill(b, 10, 1) print(hex(b)) buffer.fill(b, 16, 9) print(hex(b)) buffer.fill(b, 0, 258, 1) print(hex(b))
local s = buffer.fromstring("hello") print(buffer.tostring(s), buffer.len(s), buffer.readstring(s, 1, 3), buffer.readstring(s, 5, 0)) buffer.writestring(s, 1, "EYxx", 2) print(buffer.tostring(s)) buffer.writestring(s, 0, "J") print(buffer.tostring(s)) buffer.writestring(s, 0, 12) print(buffer.tostring(s))
for _, at in {0, 1, 7, 8, 13, 100} do for _, n in {0, 1, 5, 8, 17, 28, 32} do print(at, n, pcall(buffer.readbits, b, at, n)) end end
local w = buffer.create(6) buffer.writebits(w, 3, 5, 0x1f) print(hex(w)) buffer.writebits(w, 7, 32, 0xdeadbeef) print(hex(w), buffer.readbits(w, 7, 32)) buffer.writebits(w, 0, 0, 5) buffer.writebits(w, 40, 8, -1) print(hex(w)) buffer.writebits(w, 9, 3, 0) print(hex(w))
local v = buffer.create(24) buffer.writevectorf32x3(v, 0, vector.create(1, -2.5, 3)) buffer.writevectorf32x2(v, 12, vector.create(9, 8, 7)) print(hex(v), buffer.readvectorf32x3(v, 0), buffer.readvectorf32x2(v, 12), buffer.readvectorf32x3(v, 12))
try(buffer.create) try(buffer.create, -1) try(buffer.create, 2^40) try(buffer.create, "x") try(buffer.create, "3x") print(buffer.len(buffer.create(0)), buffer.len(buffer.create(3.9)))
try(buffer.fromstring) try(buffer.tostring, "x") try(buffer.len, nil) try(buffer.copy, c, 0, b) try(buffer.copy, c, 0, b, 0, 5) try(buffer.copy, c, -1, b, 0, 1) try(buffer.copy, c, 0, b, 17) try(buffer.copy, c, 0, 5) try(buffer.fill, c, 0) try(buffer.fill, c, 5, 0) try(buffer.fill, c, 0, 0, 5) try(buffer.fill, c, 0, 0, -1)
try(buffer.readstring, c, 0, 5) try(buffer.readstring, c, 0, -1) try(buffer.readstring, c, 0) try(buffer.writestring, c, 0, "12345") try(buffer.writestring, c, 0, "123", 4) try(buffer.writestring, c, 0, "123", -1) try(buffer.writestring, c, 0) try(buffer.writestring, c, 0, {})
try(buffer.readbits, c, -1, 1) try(buffer.readbits, c, 0, 33) try(buffer.readbits, c, 0, -1) try(buffer.readbits, c, 30, 3) try(buffer.readbits, c, 0/0, 3) try(buffer.writebits, c, 0, 33, 1) try(buffer.writebits, c, 0, 1) try(buffer.readbits, c, 2^53, 3)
try(buffer.writevectorf32x3, v, 0, 1) try(buffer.writevectorf32x3, v, 16, vector.one) try(buffer.readvectorf32x2, v, 20) try(function() return b[1] end) try(function() b.x = 1 end) try(function() return #b end)
