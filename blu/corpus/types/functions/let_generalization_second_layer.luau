
        --!strict
        local function id(x)
          return x
        end

        local f = id(function (x)
          return x
        end)

        local g = f(42)
        local h = f("hmmm")
    