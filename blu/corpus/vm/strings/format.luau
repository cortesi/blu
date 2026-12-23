-- `string.format`, with every letter and many forms.
local numbers = {0, -0, 1, -1, 0.5, 1.5, 2.5, 0.1, 1/3, 123456789, 1e15, 1e16, 1e21, 1.7976931348623157e308, 5e-324, 2^-1022, 1e-5, 0.0001, 99999.95, 9.9999995, 0.99999999, -12.345, math.huge, -math.huge, 0/0}
local forms = {"%f", "%.0f", "%.1f", "%.3f", "%.20f", "%10.2f", "%-10.2f|", "%+.2f", "% .2f", "%010.2f", "%e", "%.0e", "%.3E", "%15.4e", "%.25e", "%g", "%.3g", "%.0g", "%.17g", "%#g", "%#.3g", "%G", "%012g", "%F"}
for _, form in forms do
    local line = {}
    for i, n in numbers do line[i] = string.format(form, n) end
    print(form, table.concat(line, " "))
end
print(string.format("%.99f", 0.1)) print(string.format("%.99f", 2^-1074)) print(string.format("%.50g", 1e300))

local whole = {0, 1, -1, 255, -255, 65536, 2^31, 2^53, -2^53, 2^63, -2^63, 3.99, -3.99, "12", "0x1F"}
for _, form in {"%d", "%i", "%5d", "%-5d|", "%05d", "%+d", "% d", "%.3d", "%8.3d", "%08.3d", "%.0d", "%u", "%x", "%X", "%#x", "%#X", "%#010x", "%.8x", "%o", "%#o", "%#.0o", "%c|"} do
    local line = {}
    for i, n in whole do
        if form ~= "%c|" or tonumber(n) >= 1 and tonumber(n) < 127 then line[#line + 1] = string.format(form, n) end
    end
    print(form, table.concat(line, " "))
end

print(string.format("%s|%5s|%-5s|%.2s|%5.1s|%05s|%s", "abc", "ab", "ab", "abcdef", "xyz", "z", 12.5))
print(string.format("%q", "line\nquote\" back\\ tab\t zero\0 one\1 one2\0012 del\127 ret\r"), string.format("%q", 5))
print(string.format("%*|%*|%*|%*|%*", nil, true, 1.5, "x", vector.create(1, 2, 3)), string.format("%%|%d%%", 5), string.format(""), string.format("plain"), string.format(5))
local shown = setmetatable({}, {__tostring = function() return "<shown>" end})
print(string.format("%* %d %* %s", shown, 5, shown, "end"), `{shown} and {shown}!`)
local late = setmetatable({}, {__tostring = function() coroutine.yield("inside") return "late" end})
local co = coroutine.wrap(function() return tostring(1) end) print(co())

local function try(f, ...) print(pcall(f, ...)) end
try(string.format) try(string.format, "%d") try(string.format, "%d", "x") try(string.format, "%d", {}) try(string.format, "%s", nil) try(string.format, "%s", true)
try(string.format, "%y", 1) try(string.format, "%", 1) try(string.format, "%5", 1) try(string.format, "%123d", 1) try(string.format, "%.123f", 1)
try(string.format, "%------d", 1) try(string.format, "%5*", 1) try(string.format, "%+*", 1) try(string.format, "%s %s", 1) try(string.format, "%*")
try(string.format, "%s", shown) try(string.format, "%*", setmetatable({}, {__tostring = function() return {} end})) try(string.format, "%f", "a")
try(string.format, "%*", setmetatable({}, {__tostring = function() error("no") end})) try(string.format, {}) try(string.format, "%q", nil) try(string.format, "%.d", 0)
