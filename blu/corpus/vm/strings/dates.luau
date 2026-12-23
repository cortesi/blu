-- `os`, but for the time that the host gives.
local function try(f, ...) print(pcall(f, ...)) end
local letters = "aAbBcdHIjmMpSUwWxXyYzZ%"
for _, time in {0, 1, 951782399, 951782400, 1000000000, 1709164800, 1709251200, 1703980800, 1735603200, 4102444800, 86399, 13 * 3600, 253402300800, 1700000000.9} do
    local line = {} for i = 1, #letters do line[i] = os.date("%" .. letters:sub(i, i), time) end print(time, table.concat(line, "|"))
    local t = os.date("!*t", time) print(t.sec, t.min, t.hour, t.day, t.month, t.year, t.wday, t.yday, t.isdst, os.time(t))
end
print(os.date("!%Y-%m-%d %H:%M:%S", -1), os.date("%Y", -1), os.date("!%c", -86400 * 365), os.date("!%x %W", -62135596800), os.date("done%", 0), os.date("", 0), os.date("!", 0))
print(os.time({year = 2024, month = 2, day = 29}), os.time({year = 2024, month = 2, day = 30, hour = 0}), os.time({year = 2023, month = 14, day = 1}), os.time({year = 2023, month = 0, day = 1}), os.time({year = 2023, month = -13, day = 45, hour = 99, min = -5, sec = 1000}))
print(os.time({year = 1970, month = 1, day = 1, hour = 0}), os.time({year = 1969, month = 12, day = 31}), os.time({year = "2000", month = "1", day = "1.9"}), os.time({year = 1970, month = 1, day = 1, hour = -1}))
print(os.difftime(10, 4), os.difftime(10), os.difftime(5.9, 2.1), os.difftime(1, 5))
try(os.time, {}) try(os.time, {year = 2000}) try(os.time, {year = 2000, month = "x", day = 1}) try(os.time, 5) try(os.date, "%Q", 0) try(os.date, "%c", "x") try(os.date, {}) try(os.difftime) try(os.difftime, 1, {}) try(os.date, "*t %") 
