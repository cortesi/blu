-- Objects with methods, one class made from another
local Item = {}
Item.__index = Item

function Item.new(name, price, count)
    return setmetatable({ name = name, price = price, count = count }, Item)
end

function Item:total() return self.price * self.count end
function Item:take(n)
    if n > self.count then error("not enough " .. self.name) end
    self.count -= n
    return self
end

local Discounted = setmetatable({}, { __index = Item })
Discounted.__index = Discounted

function Discounted.new(name, price, count, percent)
    local self = Item.new(name, price, count)
    self.percent = percent
    return setmetatable(self, Discounted)
end

function Discounted:total()
    return Item.total(self) * (100 - self.percent) / 100
end

local Inventory = {}
Inventory.__index = Inventory

function Inventory.new() return setmetatable({ items = {}, byName = {} }, Inventory) end

function Inventory:add(item)
    table.insert(self.items, item)
    self.byName[item.name] = item
end

function Inventory:value()
    local sum = 0
    for _, item in self.items do sum += item:total() end
    return sum
end

function Inventory:sell(name, n)
    local item = self.byName[name]
    if not item then return false, "no " .. name end
    return pcall(item.take, item, n)
end

local stock = Inventory.new()
for i = 1, 40 do
    if i % 4 == 0 then
        stock:add(Discounted.new("item" .. i, i * 2, 10, 25))
    else
        stock:add(Item.new("item" .. i, i, 10))
    end
end

local sold, refused = 0, 0
for round = 1, 6 do
    for i = 1, 42 do
        local ok = stock:sell("item" .. i, (i + round) % 5)
        if ok then sold += 1 else refused += 1 end
    end
end
return `{sold} {refused} {stock:value()}`
