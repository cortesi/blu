
        local function id<T>(arr: { T }): { T } return arr end
        local a: { true | false }
        local b = id(a)
    