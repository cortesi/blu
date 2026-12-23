--!strict
-- A shop's orders: the kind of script that a host runs. Records, unions told apart by a field, objects, callbacks, and
-- much use of the library.

export type Money = { amount: number, currency: string }

export type Item = {
    id: number,
    name: string,
    price: Money,
    tags: { string },
    weight: number?,
}

export type Line = { item: Item, count: number }

export type Status = "open" | "paid" | "sent" | "returned"

export type Event =
    { kind: "created", at: number }
    | { kind: "paid", at: number, by: string }
    | { kind: "sent", at: number, parcel: string, weight: number }
    | { kind: "returned", at: number, reason: string? }

export type Order = {
    id: number,
    customer: string,
    status: Status,
    lines: { Line },
    history: { Event },
    note: string?,
}

type Result<T> = { ok: true, value: T } | { ok: false, message: string }
type Map<K, V> = { [K]: V }
type Predicate<T> = (T) -> boolean

local RATES: Map<string, number> = { AUD = 1, NZD = 0.92, USD = 1.52, EUR = 1.64 }
local HEAVY = 20

local function ok<T>(value: T): Result<T>
    return { ok = true, value = value }
end

local function fail<T>(message: string): Result<T>
    return { ok = false, message = message }
end

local function map<T, U>(list: { T }, change: (T, number) -> U): { U }
    local out: { U } = table.create(#list)
    for index, value in list do
        out[index] = change(value, index)
    end
    return out
end

local function filter<T>(list: { T }, keep: Predicate<T>): { T }
    local out: { T } = {}
    for _, value in list do
        if keep(value) then
            table.insert(out, value)
        end
    end
    return out
end

local function fold<T, A>(list: { T }, start: A, step: (A, T) -> A): A
    local sum = start
    for _, value in list do
        sum = step(sum, value)
    end
    return sum
end

local function convert(money: Money, currency: string): Result<Money>
    local from, to = RATES[money.currency], RATES[currency]
    if not from then
        return fail(`no rate for {money.currency}`)
    elseif not to then
        return fail(`no rate for {currency}`)
    end
    return ok({ amount = money.amount * from / to, currency = currency })
end

local function format_money(money: Money): string
    return string.format("%s %.2f", money.currency, money.amount)
end

local function describe(event: Event): string
    if event.kind == "created" then
        return `created at {event.at}`
    elseif event.kind == "paid" then
        return `paid by {event.by} at {event.at}`
    elseif event.kind == "sent" then
        local size = if event.weight > HEAVY then "heavy" else "light"
        return `sent {size} parcel {event.parcel}`
    else
        local reason = event.reason
        if reason then
            return "returned: " .. reason:lower()
        end
        return "returned"
    end
end

local Store = {}
Store.__index = Store

type StoreData = {
    orders: Map<number, Order>,
    last: number,
    listeners: { (Order, Event) -> () },
}

export type Store = typeof(setmetatable({} :: StoreData, Store))

function Store.new(): Store
    local data: StoreData = { orders = {}, last = 0, listeners = {} }
    return setmetatable(data, Store)
end

function Store.listen(self: Store, listener: (Order, Event) -> ())
    table.insert(self.listeners, listener)
end

function Store.record(self: Store, order: Order, event: Event)
    table.insert(order.history, event)
    for _, listener in self.listeners do
        listener(order, event)
    end
end

function Store.create(self: Store, customer: string, lines: { Line }): Result<Order>
    if #lines == 0 then
        return fail("an order needs a line")
    end
    for index, line in lines do
        if line.count < 1 or line.count ~= math.floor(line.count) then
            return fail(string.format("line %d has a bad count: %d", index, line.count))
        end
    end
    self.last += 1
    local order: Order = {
        id = self.last,
        customer = customer,
        status = "open",
        lines = lines,
        history = {},
    }
    self.orders[order.id] = order
    self:record(order, { kind = "created", at = os.time() })
    return ok(order)
end

function Store.total(self: Store, id: number, currency: string): Result<Money>
    local order = self.orders[id]
    if order == nil then
        return fail(`no order {id}`)
    end
    local sum = 0
    for _, line in order.lines do
        local price = convert(line.item.price, currency)
        if not price.ok then
            return fail(price.message)
        end
        sum += price.value.amount * line.count
    end
    return ok({ amount = sum, currency = currency })
end

function Store.pay(self: Store, id: number, by: string): Result<Order>
    local order = self.orders[id]
    if not order then
        return fail(`no order {id}`)
    end
    if order.status ~= "open" then
        return fail(`order {id} is {order.status}`)
    end
    order.status = "paid"
    self:record(order, { kind = "paid", at = os.time(), by = by })
    return ok(order)
end

function Store.find(self: Store, wanted: Predicate<Order>): { Order }
    local out: { Order } = {}
    for _, order in pairs(self.orders) do
        if wanted(order) then
            table.insert(out, order)
        end
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end

local function weight_of(order: Order): number
    return fold(order.lines, 0, function(sum, line)
        return sum + (line.item.weight or 0) * line.count
    end)
end

local function tags_of(order: Order): { string }
    local seen: { [string]: boolean } = {}
    local out: { string } = {}
    for _, line in order.lines do
        for _, tag in line.item.tags do
            if not seen[tag] then
                seen[tag] = true
                out[#out + 1] = tag
            end
        end
    end
    table.sort(out)
    return out
end

local function parse_line(items: Map<string, Item>, text: string): Result<Line>
    local count, name = text:match("^(%d+)%s+(.+)$")
    if not count or not name then
        return fail(`can't read "{text}"`)
    end
    local item = items[name]
    if not item then
        return fail(`no item called {name}`)
    end
    return ok({ item = item, count = tonumber(count) or 0 })
end

local function report(store: Store, currency: string): string
    local lines: { string } = {}
    local totals: Map<Status, number> = {}
    for _, order in store:find(function(order) return order.status ~= "returned" end) do
        local total = store:total(order.id, currency)
        local shown = if total.ok then format_money(total.value) else total.message
        lines[#lines + 1] = string.format("%04d %-20s %s", order.id, order.customer, shown)
        totals[order.status] = (totals[order.status] or 0) + 1
        if order.note then
            lines[#lines + 1] = "     " .. order.note:sub(1, 60)
        end
        local weight = weight_of(order)
        if weight > HEAVY then
            lines[#lines + 1] = `     heavy: {weight} kg, {table.concat(tags_of(order), ", ")}`
        end
        for _, text in map(order.history, describe) do
            lines[#lines + 1] = "     " .. text
        end
    end
    for status, count in totals do
        lines[#lines + 1] = `{status}: {count}`
    end
    return table.concat(lines, "\n")
end

local items: Map<string, Item> = {}
for index, name in { "lamp", "desk", "chair", "shelf" } do
    items[name] = {
        id = index,
        name = name,
        price = { amount = 10 * index, currency = if index % 2 == 0 then "AUD" else "USD" },
        tags = { "home", if index > 2 then "large" else "small" },
        weight = if index == 1 then nil else index * 4,
    }
end

local store = Store.new()
local log: { string } = {}
store:listen(function(order, event)
    table.insert(log, `{order.id}: {describe(event)}`)
end)

local wanted = { "2 lamp", "1 desk", "4 chair", "none", "3 sofa" }
local read = map(wanted, function(text)
    return parse_line(items, text)
end)
local good: { Line } = {}
for _, result in read do
    if result.ok then
        table.insert(good, result.value)
    else
        table.insert(log, result.message)
    end
end

local created = store:create("Ada", good)
if created.ok then
    created.value.note = "Leave it at the back door"
    local paid = store:pay(created.value.id, "card")
    assert(paid.ok, "the order is paid")
end

local large = filter(store:find(function(order) return weight_of(order) > HEAVY end), function(order)
    return order.status == "paid"
end)

return { report = report(store, "AUD"), large = #large, log = log }
