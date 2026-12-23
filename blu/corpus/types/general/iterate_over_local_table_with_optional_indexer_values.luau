
        --!strict
        type TypeA = {Value: any}

        local list = {} :: {[string]: TypeA?}

        for index, a in list do
            a.Value = 1
        end
    