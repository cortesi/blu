
        type Array<T> = { [number]: T }
        type Object = { [string]: any }

        return function(t: Object | Array<any>)
            if not table.isfrozen(t) then
                table.clear(t)
            end
        end
    