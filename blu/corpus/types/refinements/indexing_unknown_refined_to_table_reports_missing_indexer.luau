
        local empty: {} = {}
        print(empty[1])

        const function refinedWithType(object: unknown)
            if type(object) ~= `table` then
                return nil
            end

            print(object[1])
            return nil
        end

        const function refinedWithTypeof(object: unknown)
            if typeof(object) ~= `table` then
                return nil
            end

            print(object[1])
            return nil
        end
    