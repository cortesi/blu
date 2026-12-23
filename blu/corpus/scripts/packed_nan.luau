-- A floating-point write stores the same quiet NaN regardless of sign, payload or host.
local b = buffer.create(24)
buffer.writeu32(b, 0, 0x12345678)
buffer.writeu32(b, 4, 0xfffabcde)
local payload = buffer.readf64(b, 0)
local zero = tonumber("0")
for _, n in {math.nan, -math.nan, payload, zero / zero, -(zero / zero)} do
    buffer.writef32(b, 0, n)
    buffer.writef64(b, 4, n)
    assert(buffer.readu32(b, 0) == 0x7fc00000)
    assert(buffer.readu32(b, 4) == 0 and buffer.readu32(b, 8) == 0x7ff80000)

    local little = buffer.readstring(b, 0, 12)
    assert(string.pack("<fd", n, n) == little)
    assert(string.pack(">nf", n, n) == string.reverse(little))

    local v = vector.create(n, -n, n)
    buffer.writevectorf32x3(b, 0, v)
    buffer.writevectorf32x2(b, 12, v)
    for offset = 0, 16, 4 do
        assert(buffer.readu32(b, offset) == 0x7fc00000)
    end
end
return "OK"
