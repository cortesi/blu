export type Row<T> = { value: T }
export type Txn<T> = { count: (self: Txn<T>) -> number }
export type Rowset<T> = {
insert: (self: Rowset<T>, value: T) -> Row<T>,
transaction: <R>(self: Rowset<T>, fn: (txn: Txn<T>) -> R) -> R,
}
local rowset: { mk: <T>(seed: T) -> Rowset<T> } = nil :: any
return rowset