-- string.pack, packsize and unpack.
local function try(f, ...) print(pcall(f, ...)) end
local function hex(s) return (s:gsub(".", function(c) return ("%02x"):format(c:byte()) end)) end
for _, c in {{"b", -5}, {"B", 250}, {"h", -300}, {"H", 60000}, {"l", -2^53}, {"L", 2^53}, {"j", -7}, {"J", 7}, {"T", 9}, {"f", 1.5}, {"d", -1/3}, {"n", 1e300}, {"i", -2}, {"i3", -2}, {"I5", 2^39}, {"i16", -2},
    {"I16", 5}, {"s", "abc"}, {"s1", "abc"}, {"z", "abc"}, {"c5", "abc"}, {"c3", "abc"}, {"f", 0/0}, {"d", math.huge}} do
    for _, order in {"", "<", ">", "=", "!", ">!4"} do
        local packed = string.pack(order .. c[1], c[2])
        print(order .. c[1], c[2], hex(packed), string.unpack(order .. c[1], packed))
    end
end
print(hex(string.pack("!8 b i8 b h", 1, 2, 3, 4)), hex(string.pack("!4 b Xi4 b", 1, 2)), hex(string.pack("bxxb", 1, 2)), hex(string.pack("!2 b i4", 1, 2)))
print(string.packsize("b"), string.packsize("!8 b i8"), string.packsize("i3 i7"), string.packsize("c10"), string.packsize(""), string.packsize("!4 b Xi4"), string.packsize("d f"))
print(string.unpack("b b b", "\1\2\3")) print(string.unpack("b", "\1\2\3", 3)) print(string.unpack("b", "\1\2\3", -1)) print(string.unpack("", "abc")) print(string.unpack("z s1 c2", "ab\0\3xyzpq"))
for _, f in {"b", "y", "c", "i17", "i0", "X", "Xz", "Xc1", "!3 i4", "!16 i16", "c99999999999", "!i3", "i", "s", "z", "s1", "c2147483647"} do
    try(string.packsize, f) try(string.pack, f, 1) try(string.unpack, f, "a")
end
try(string.pack, "b", 128) try(string.pack, "b", -129) try(string.pack, "B", 256) try(string.pack, "B", -1) try(string.pack, "c2", "abc") try(string.pack, "s1", ("x"):rep(256)) try(string.pack, "z", "a\0b")
try(string.pack, "b") try(string.pack, "b", "x") try(string.pack, "z") try(string.pack, "d", {}) try(string.pack) try(string.unpack, "b") try(string.unpack, "b", "") try(string.unpack, "i4", "abc")
try(string.unpack, "z", "abc") try(string.unpack, "s1", "\5abc") try(string.unpack, "b", "abc", 5) try(string.unpack, "b", "abc", 4) try(string.unpack, "i9", ("\1"):rep(9)) try(string.unpack, "i16", ("\255"):rep(16))
