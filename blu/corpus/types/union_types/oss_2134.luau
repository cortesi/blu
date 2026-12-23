
        local function addIndex <A, B, C> (op: ((value: A) -> B, array: {A}) -> {C})
            return function <K> (idxOp: (key: K, value: A) -> B, tbl: { [K]: A })
                return {} :: { [K]: C }
            end
        end

        local function filter <A, K> (predicate: (value: A) -> boolean, tbl: {[K]: A })
            return {} :: { A }
        end

        local function map <A, B, K> (mapper: (value: A) -> B, tbl: {[K]: A })
            return {} :: { B }
        end

        local function filterWithIndex(index: string, value: string): boolean
            return true :: boolean
        end

        local function mapWithIndex(index: string, value: string): string
            return "" :: string
        end

        local myArr = {first = "hi", second = "there", third = "what"}

        local filterTest = addIndex(filter)
        local filterResult = filterTest(filterWithIndex, myArr)

        local mapTest = addIndex(map)
        local mapResult = mapTest(mapWithIndex, myArr)
    