-- `utf8`.
local function try(f, ...) print(pcall(f, ...)) end
local texts = {"", "abc", "héllo", "日本語", "😀x", "\u{10FFFF}", "a\x80b", "\xC0\x80", "\xED\xA0\x80", "\xF4\x90\x80\x80", "\xE2\x82", "\xFF", "é́"}
for _, s in texts do
    print(#s, utf8.len(s)) try(utf8.codepoint, s, 1, -1) try(utf8.len, s, 2) try(utf8.len, s, 1, 1)
    try(function() local out = {} for at, code in utf8.codes(s) do out[#out + 1] = at .. ":" .. code end return table.concat(out, " ") end)
    for n = -4, 4 do try(utf8.offset, s, n) end
    for i = 1, #s do try(utf8.offset, s, 0, i) try(utf8.offset, s, 1, i) try(utf8.offset, s, -1, i) end
    local parts = {} for c in s:gmatch(utf8.charpattern) do parts[#parts + 1] = #c end print(table.concat(parts, ","))
end
print(utf8.char(), utf8.char(72, 228, 26085, 128512), #utf8.char(0), #utf8.char(0xD800), utf8.char("65")) print(#utf8.charpattern, utf8.charpattern:byte(1, -1))
try(utf8.char, -1) try(utf8.char, 0x110000) try(utf8.char, "x") try(utf8.char, 65, {}) try(utf8.len) try(utf8.len, "abc", 5) try(utf8.len, "abc", 4) try(utf8.len, "abc", 0) try(utf8.len, "abc", 1, 4) try(utf8.len, "abc", 3, 1) try(utf8.len, "abc", -1)
try(utf8.codepoint) try(utf8.codepoint, "abc", 0) try(utf8.codepoint, "abc", 4) try(utf8.codepoint, "abc", 1, 9) try(utf8.codepoint, "abc", 3, 1) try(utf8.offset, "abc") try(utf8.offset, "abc", 1, 5) try(utf8.offset, "abc", 1, 4) try(utf8.offset, "abc", -1, -1)
try(utf8.codes) try(utf8.codes, {}) print(select("#", utf8.codes("x")), utf8.len(123))
