local function after_do_return(x: number): number
    do
        return x + 1
    end
    local dead_a = 10
    return dead_a
end

local function after_branch_returns(cond: boolean): number
    if cond then
        return 1
    else
        return 2
    end
    local dead_c = 30
    return dead_c
end

local function after_error(cond: boolean): number
    if cond then
        error("boom")
        local dead_b = 20
        return dead_b
    end
    return 1
end

return { a = after_do_return, b = after_branch_returns, c = after_error }
