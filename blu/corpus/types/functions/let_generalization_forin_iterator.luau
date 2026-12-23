
        local makeIter = function(arr)
            local i = 0
            return function()
                i = i + 1
                return arr[i]
            end
        end
        local nums = makeIter({1, 2, 3})
        local strs = makeIter({"a", "b", "c"})
    