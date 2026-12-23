export type Order = { id: number }
declare extern type Door with
    read knock: (self: Door) -> string
end
declare doors: { read open: () -> Door }
