-- Tables of tables, with small helpers for the cells
local N = 14

local function index(row, column) return (row - 1) * N + column end

local function filled(f)
    local m = table.create(N * N, 0)
    for row = 1, N do
        for column = 1, N do m[index(row, column)] = f(row, column) end
    end
    return m
end

local function multiply(a, b)
    local out = table.create(N * N, 0)
    for row = 1, N do
        for column = 1, N do
            local sum = 0
            for k = 1, N do sum += a[index(row, k)] * b[index(k, column)] end
            out[index(row, column)] = sum
        end
    end
    return out
end

local function transpose(a)
    local rows = {}
    for column = 1, N do
        local row = {}
        for k = 1, N do row[k] = a[index(k, column)] end
        table.insert(rows, row)
    end
    return rows
end

local a = filled(function(row, column) return (row * 3 + column) % 7 end)
local b = filled(function(row, column) return if row == column then 1 else (row + column) % 3 end)
local rows = transpose(multiply(a, b))
local trace = 0
for i = 1, N do trace += rows[i][i] end
return trace
