-- The game of life on a grid that wraps around
local WIDTH, HEIGHT = 16, 12
local ALIVE, DEAD = 1, 0

local function wrap(n, size)
    if n < 1 then return size end
    if n > size then return 1 end
    return n
end

local function grid()
    local cells = {}
    for y = 1, HEIGHT do
        cells[y] = {}
        for x = 1, WIDTH do cells[y][x] = DEAD end
    end
    return cells
end

local function neighbours(cells, x, y)
    local count = 0
    for dy = -1, 1 do
        for dx = -1, 1 do
            if dx ~= 0 or dy ~= 0 then
                count += cells[wrap(y + dy, HEIGHT)][wrap(x + dx, WIDTH)]
            end
        end
    end
    return count
end

local function step(cells)
    local new = grid()
    for y = 1, HEIGHT do
        for x = 1, WIDTH do
            local n = neighbours(cells, x, y)
            if n == 3 or (n == 2 and cells[y][x] == ALIVE) then new[y][x] = ALIVE end
        end
    end
    return new
end

local cells = grid()
for _, at in { { 2, 1 }, { 3, 2 }, { 1, 3 }, { 2, 3 }, { 3, 3 }, { 9, 6 }, { 10, 6 }, { 11, 6 } } do
    cells[at[2]][at[1]] = ALIVE
end
for _ = 1, 4 do cells = step(cells) end

local lines = {}
for y, row in cells do
    local line = {}
    for x, cell in row do line[x] = if cell == ALIVE then "#" else "." end
    lines[y] = table.concat(line)
end
return table.concat(lines, "\n")
