--!strict
type Order = {id: number, status: "open" | "paid"}
type Result<T> = {ok: true, value: T} | {ok: false}
local function ok<T>(value: T): Result<T> return {ok = true, value = value} end
local function pay(order: Order): Result<Order>
    if order.status ~= "open" then return {ok = false} end
    order.status = "paid"
    return ok(order)
end
local function check(order: Order): Result<Order>
    if order.status ~= "open" then return {ok = false} end
    return ok(order)
end
local function wrong(order: Order)
    if order.status == "open" then order.status = "lost" end
end
