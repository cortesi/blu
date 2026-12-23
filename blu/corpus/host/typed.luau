-- Everything here is right, for the checker as for the host. The types have the names that they have in Blood.
local shop = require("host/shop")
local order: Order = assert(find(7))
local saved: Order = save(order).order
local again: shop.Order = assert(shop.find(saved.id))
again.status = "on its way"
again.note = "ring twice"
again.note = nil
table.insert(again.lines, {sku = "pot", count = 2})
print(shop.save(again).itemCount, #again.lines)

-- What may be nil can be left out, and what the host only reads can be narrower than it asks for, or have more fields.
local function made(status: "Open", line: {sku: string, count: number, colour: string})
    return {id = 1, status = status, lines = {line}, isGift = false, extra = {}}
end
local receipt = save(made("Open", {sku = "tea", count = 3, colour = "green"}))
print(receipt.order.status, receipt.order.note, receipt.itemCount)
print(save({id = 2, status = "on its way", lines = {}, isGift = true}).order.id)

local words: Pair_string = swap({first = "a", second = "b"})
print(words.first, sum({first = 1, second = 2.5}))
local n, odd = halve(7)
print(n + 1, not odd, stockOf({tea = 4}).tea, stockOf({tea = 40}, 50).tea, stockOf({cup = 1}, nil).cup)

-- Any number of values.
local first, second = reverse("x", 1, "two")
print(first, second)

local function visit(door: Door, times: number?): string
    if times then return door:knock(times) end
    return door:knock()
end
local front = doors.door(12)
print(visit(front), visit(front, 2), front.number * 2, front:fits(doors.key(12)), tostring(front))
local owners: {[Door]: string} = {[front] = "Ada"}
print(owners[doors.door(12)])
