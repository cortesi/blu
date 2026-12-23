local function f(name, n)
    print(`hello {name}, 100% of {n + 1} and {"text"}`)
    local s = `{name}{n}`
    return `{s}!`
end
return `plain`, `{f}`
