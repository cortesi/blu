local function deeper(): number
    return deeper() + 1
end
deeper()
