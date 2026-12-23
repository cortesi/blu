-- A host struct arrives as a plain table, and a changed one goes back.
local order = find(7)
print(order.id, order.status, order.isGift, order.is_gift, order.note)
for i, line in order.lines do print(i, line.sku, line.count) end

order.status = "on its way"
order.note = "ring twice"
table.insert(order.lines, {sku = "pot", count = 255})
local receipt = save(order)
local saved = receipt.order
print(saved ~= order, saved.status, saved.note, saved.isGift, #saved.lines, saved.lines[3].count, receipt.itemCount)

print(find(8))
local pair = swap({first = "a", second = "b"})
print(pair.first, pair.second)
print(count({name = "root", children = {{name = "x", children = {}}, {name = "y", children = {{name = "z", children = {}}}}}}))
