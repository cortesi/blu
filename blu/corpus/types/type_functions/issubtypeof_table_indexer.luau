
        type function issub(a, b)
            return types.singleton(a:issubtypeof(b))
        end

        type Arr = { [number]: string }
        type Map = { [string]: number }
        type NumStrArray = { [number]: string | number }
        type ReadArr = { read [number]: string }
        type ReadNumStrArray = { read [number]: string | number }

        local a: issub<Arr, Map>
        local b: issub<{ [number]: string }, NumStrArray>
        local c: issub<ReadArr, ReadNumStrArray>
    