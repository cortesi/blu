
        export type Parent = {
            Func1:<P...> (self: Parent, value: boolean, P...) -> (Parent?),
            Func2: (self: Parent, value: boolean) -> (Parent?),
        }

        export type Child = {
            Parent: Parent,
            Func: (self: Child) -> (Child?),
        }

        local Parent = {} :: Parent
        local Child = {} :: Child

        function Parent:Func1(value, ...)
            if value then return self else return nil end
        end

        function Parent:Func2(value)
            if value then return self else return nil end
        end

        function Child:Func()
            if math.random() > 0.5 then return self else return nil end
        end
    