-- What a `type function` can use: the `types` library, and the types that it gets and gives back.
--
-- A type is an empty table to a script. What it stands for is a node, in `node_of`. A node that has an `id` is a type of the
-- checker, and its parts are only fetched when somebody looks. Changing a node takes its `id` away, and then the checker
-- builds a new type from the parts.
local host, library, constants = ...

local error, type, typeof, tostring, pairs, next, select = error, type, typeof, tostring, pairs, next, select
local setmetatable, unpack, sort, freeze = setmetatable, table.unpack, table.sort, table.freeze

local Type = {}
local node_of = setmetatable({}, { __mode = "k" })
-- Nodes by id. Those of an alias stay as they are, and serve every run. The others belong to one run, or to one copy.
local lasting, family = {}, {}
local changed = false

local function node(id, of)
    local found = of[id]
    if not found then
        found = { id = id, of = of }
        of[id] = found
    end
    return found
end

local function nodes(ids, of)
    local out = {}
    for i, id in ids do out[i] = node(id, of) end
    return out
end

local function load(n)
    if n.tag then return n end
    local of = n.of
    local tag, a, b, c, d, e, f = host.describe(n.id)
    n.tag = tag
    if tag == "singleton" then
        n.value = a
    elseif tag == "negation" then
        n.inner = node(a, of)
    elseif tag == "union" or tag == "intersection" then
        n.parts = nodes(a, of)
    elseif tag == "generic" then
        n.name, n.pack = a, b
    elseif tag == "function" then
        n.args = { head = nodes(a, of), tail = b and node(b, of) }
        n.returns = { head = nodes(c, of), tail = d and node(d, of) }
        n.generics = nodes(e, of)
    elseif tag == "table" or tag == "extern" then
        n.props = {}
        for i, name in a do
            n.props[name] = { read = b[i] and node(b[i], of) or nil, write = c[i] and node(c[i], of) or nil }
        end
        if d then n.indexer = { key = node(d[1], of), read = node(d[2], of), write = d[3] and node(d[3], of) or nil } end
        n.metatable = e and node(e, of)
        n.parent = f and node(f, of)
    end
    return n
end

local function show(n)
    if not n then return nil end
    local object = n.object
    if not object then
        object = setmetatable({}, Type)
        n.object = object
        node_of[object] = n
    end
    return object
end

local function show_all(list)
    local out = {}
    for i, n in list do out[i] = show(n) end
    return out
end

-- The node of an argument. `level` is how far away the script is that passed it.
local function want(object, what, level)
    local n = node_of[object]
    if not n then error(what .. " must be a type, not " .. typeof(object), (level or 2) + 1) end
    return load(n)
end

local function want_all(list, what)
    if list == nil then return {} end
    if type(list) ~= "table" or node_of[list] then error(what .. " must be a table of types", 3) end
    local out = {}
    for i = 1, #list do out[i] = want(list[i], what, 3) end
    return out
end

local function want_name(key)
    local n = want(key, "the key", 3)
    if n.tag ~= "singleton" or type(n.value) ~= "string" then error("the key must be a string singleton, not " .. n.tag, 3) end
    return n.value
end

local function want_metatable(object, level)
    if object == nil then return nil end
    local n = want(object, "the metatable", level + 1)
    if n.tag ~= "table" then error("the metatable must be a table type, not " .. n.tag, level + 1) end
    return n
end

-- Gets a node ready to change.
local function edit(self)
    local n = want(self, "self", 3)
    if n.of == lasting then error("this type belongs to an alias: change a copy, from types.copy", 3) end
    if n.id then
        n.id = nil
        changed = true
    end
    return n
end

local function make(n)
    n.of = family
    return n
end

-- Calls `visit` with each part of a node that's loaded.
local function each_part(n, visit)
    if n.inner then visit(n.inner) end
    for _, p in n.parts or {} do visit(p) end
    for _, p in n.generics or {} do visit(p) end
    for _, list in { n.args or false, n.returns or false } do
        if list then
            for _, p in list.head do visit(p) end
            if list.tail then visit(list.tail) end
        end
    end
    for _, p in n.props or {} do
        if p.read then visit(p.read) end
        if p.write then visit(p.write) end
    end
    if n.indexer then
        visit(n.indexer.key)
        visit(n.indexer.read)
        if n.indexer.write then visit(n.indexer.write) end
    end
    if n.metatable then visit(n.metatable) end
end

-- What to give the checker for a node: its id if nothing in it changed, or else the node.
local function finish(n)
    if changed then
        local all, seen = { n }, { [n] = true }
        local at = 1
        while all[at] do
            each_part(all[at], function(p)
                if not seen[p] then
                    seen[p] = true
                    all[#all + 1] = p
                end
            end)
            at += 1
        end
        -- Whatever contains a change is changed too.
        repeat
            local again = false
            for _, m in all do
                if m.id then
                    each_part(m, function(p)
                        if not p.id then m.id = nil end
                    end)
                    again = again or not m.id
                end
            end
        until not again
    end
    return n.id or n
end

local function same(a, b, assumed)
    if a == b or a.id and a.id == b.id then return true end
    load(a)
    load(b)
    if a.tag ~= b.tag or a.value ~= b.value or a.name ~= b.name or a.pack ~= b.pack then return false end
    if a.tag == "extern" then return false end
    if a.tag ~= "table" and a.tag ~= "function" and a.tag ~= "union" and a.tag ~= "intersection" and a.tag ~= "negation" then return true end
    local pairs_of = assumed[a]
    if not pairs_of then
        pairs_of = {}
        assumed[a] = pairs_of
    end
    if pairs_of[b] then return true end
    pairs_of[b] = true
    local function both(x, y)
        if x and y then return same(x, y, assumed) end
        return not x and not y
    end
    local function lists(x, y)
        if #x.head ~= #y.head or not both(x.tail, y.tail) then return false end
        for i, p in x.head do
            if not same(p, y.head[i], assumed) then return false end
        end
        return true
    end
    if a.tag == "negation" then return same(a.inner, b.inner, assumed) end
    if a.tag == "function" then
        return lists(a.args, b.args) and lists(a.returns, b.returns) and lists({ head = a.generics }, { head = b.generics })
    end
    if a.parts then
        if #a.parts ~= #b.parts then return false end
        for _, p in a.parts do
            local found = false
            for _, q in b.parts do found = found or same(p, q, assumed) end
            if not found then return false end
        end
        return true
    end
    for name, p in a.props do
        local q = b.props[name]
        if not q or not both(p.read, q.read) or not both(p.write, q.write) then return false end
    end
    for name in b.props do
        if not a.props[name] then return false end
    end
    local i, j = a.indexer, b.indexer
    if (i == nil) ~= (j == nil) then return false end
    if i and not (same(i.key, j.key, assumed) and same(i.read, j.read, assumed) and both(i.write, j.write)) then return false end
    -- Ruau compares a table's properties and indexer. Its metatable belongs to the lookup rules.
    return true
end

local function copy(n, done)
    if done[n] then return done[n] end
    if n.id then
        -- The parts of a copy are copies too, but only once somebody looks at them.
        done.family = done.family or {}
        done[n] = node(n.id, done.family)
        return done[n]
    end
    local out = { tag = n.tag, value = n.value, name = n.name, pack = n.pack, of = family }
    done[n] = out
    local function list(from)
        local to = {}
        for i, p in from do to[i] = copy(p, done) end
        return to
    end
    local function maybe(p) return if p then copy(p, done) else nil end
    out.inner = maybe(n.inner)
    out.metatable = maybe(n.metatable)
    if n.parts then out.parts = list(n.parts) end
    if n.generics then out.generics = list(n.generics) end
    if n.args then out.args = { head = list(n.args.head), tail = maybe(n.args.tail) } end
    if n.returns then out.returns = { head = list(n.returns.head), tail = maybe(n.returns.tail) } end
    if n.props then
        out.props = {}
        for name, p in n.props do out.props[name] = { read = maybe(p.read), write = maybe(p.write) } end
    end
    if n.indexer then
        out.indexer = { key = copy(n.indexer.key, done), read = copy(n.indexer.read, done), write = maybe(n.indexer.write) }
    end
    return out
end

-- The types library

local types = {}
local texts = {}
for name, id in constants do
    if name ~= "true" and name ~= "false" and name ~= "nil" then types[name] = show(node(id, lasting)) end
end

function types.singleton(value)
    if value == nil then return show(node(constants["nil"], lasting)) end
    if type(value) == "boolean" then return show(node(constants[tostring(value)], lasting)) end
    if type(value) ~= "string" then error("a singleton is a string, a boolean or nil, not " .. typeof(value), 2) end
    local found = texts[value]
    if not found then
        found = make { tag = "singleton", value = value }
        texts[value] = found
    end
    return show(found)
end

function types.generic(name, pack)
    if type(name) ~= "string" then error("the name of a generic must be a string, not " .. typeof(name), 2) end
    return show(make { tag = "generic", name = name, pack = pack == true })
end

function types.negationof(ty)
    local n = want(ty, "the type")
    if n.tag == "table" or n.tag == "function" then error("a " .. n.tag .. " type can't be negated", 2) end
    return show(make { tag = "negation", inner = n })
end

local function combined(tag, none)
    return function(...)
        local parts = {}
        for i = 1, select("#", ...) do parts[i] = want((select(i, ...)), "argument #" .. i) end
        if #parts == 0 then return none end
        if #parts == 1 then return show(parts[1]) end
        return show(make { tag = tag, parts = parts })
    end
end

types.unionof = combined("union", types.never)
types.intersectionof = combined("intersection", types.unknown)

function types.optional(ty)
    local n = want(ty, "the type")
    local parts = if n.tag == "union" then table.clone(n.parts) else { n }
    parts[#parts + 1] = node(constants["nil"], lasting)
    return show(make { tag = "union", parts = parts })
end

local function property(value, level)
    if type(value) == "table" and not node_of[value] then
        return {
            read = value.read ~= nil and want(value.read, "the type to read", level + 1) or nil,
            write = value.write ~= nil and want(value.write, "the type to write", level + 1) or nil,
        }
    end
    local n = want(value, "the type of a property", level + 1)
    return { read = n, write = n }
end

function types.newtable(props, indexer, metatable)
    local n = make { tag = "table", props = {} }
    if props ~= nil and (type(props) ~= "table" or node_of[props]) then error("the properties must be a table", 2) end
    for key, value in props or {} do n.props[want_name(key)] = property(value, 2) end
    if indexer ~= nil then
        if type(indexer) ~= "table" or node_of[indexer] then error("the indexer must be a table", 2) end
        n.indexer = {
            key = want(indexer.index, "'index'"),
            read = want(indexer.readresult, "'readresult'"),
            write = indexer.writeresult ~= nil and want(indexer.writeresult, "'writeresult'") or nil,
        }
    end
    n.metatable = want_metatable(metatable, 2)
    return show(n)
end

local function want_list(head, tail)
    return { head = want_all(head, "the types"), tail = tail ~= nil and want(tail, "the tail", 3) or nil }
end

function types.newfunction(params, returns, generics)
    params, returns = params or {}, returns or {}
    if type(params) ~= "table" or type(returns) ~= "table" then error("parameters and returns must be tables with 'head' and 'tail'", 2) end
    return show(make {
        tag = "function",
        args = want_list(params.head, params.tail),
        returns = want_list(returns.head, returns.tail),
        generics = want_all(generics, "the generics"),
    })
end

function types.copy(ty) return show(copy(want(ty, "the type"), {})) end

freeze(types)

-- What types can do

local any, of_tag = {}, {}
for _, tag in { "singleton", "negation", "union", "intersection", "table", "extern", "function", "generic" } do of_tag[tag] = {} end

function any:is(tag) return want(self, "self").tag == tag end
function any:issubtypeof(other) return host.fits(finish(want(self, "self")), finish(want(other, "the other type"))) end

function of_tag.singleton:value() return want(self, "self").value end
function of_tag.negation:inner() return show(want(self, "self").inner) end
function of_tag.union:components() return show_all(want(self, "self").parts) end
of_tag.intersection.components = of_tag.union.components
function of_tag.generic:name() return want(self, "self").name end
function of_tag.generic:ispack() return want(self, "self").pack end

local object = of_tag.table

function object:properties()
    local n = want(self, "self")
    local names, out = {}, {}
    for name in n.props do names[#names + 1] = name end
    sort(names)
    for _, name in names do out[types.singleton(name)] = { read = show(n.props[name].read), write = show(n.props[name].write) } end
    return out
end

function object:readproperty(key)
    local p = want(self, "self").props[want_name(key)]
    return p and show(p.read)
end

function object:writeproperty(key)
    local p = want(self, "self").props[want_name(key)]
    return p and show(p.write)
end

function object:indexer()
    local i = want(self, "self").indexer
    return i and { index = show(i.key), readresult = show(i.read), writeresult = show(i.write) }
end

function object:readindexer()
    local i = want(self, "self").indexer
    return i and { index = show(i.key), result = show(i.read) }
end

function object:writeindexer()
    local i = want(self, "self").indexer
    return i and i.write and { index = show(i.key), result = show(i.write) } or nil
end

function object:metatable() return show(want(self, "self").metatable) end

for name, method in object do of_tag.extern[name] = method end
function of_tag.extern:readparent() return show(want(self, "self").parent) end
of_tag.extern.writeparent = of_tag.extern.readparent

function object:setproperty(key, value)
    local n, name = edit(self), want_name(key)
    n.props[name] = if value == nil then nil else property(value, 2)
end

local function set_access(self, key, value, access)
    local n, name = edit(self), want_name(key)
    local p = n.props[name] or {}
    p[access] = if value == nil then nil else want(value, "the type of a property", 3)
    n.props[name] = if p.read or p.write then p else nil
end

function object:setreadproperty(key, value) set_access(self, key, value, "read") end
function object:setwriteproperty(key, value) set_access(self, key, value, "write") end

function object:setindexer(index, result)
    local n = edit(self)
    local key = want(index, "the index")
    local value = want(result, "the result")
    n.indexer = if key.tag == "never" then nil else { key = key, read = value, write = value }
end

function object:setreadindexer(index, result)
    local n = edit(self)
    n.indexer = { key = want(index, "the index"), read = want(result, "the result") }
end

function object:setwriteindexer(index, result)
    local n = edit(self)
    local value = want(result, "the result")
    n.indexer = { key = want(index, "the index"), read = n.indexer and n.indexer.read or value, write = value }
end

function object:setmetatable(metatable)
    local n = edit(self)
    n.metatable = want_metatable(metatable, 2)
end

local callable = of_tag["function"]

local function shown_list(list) return { head = show_all(list.head), tail = show(list.tail) } end

function callable:parameters() return shown_list(want(self, "self").args) end
function callable:returns() return shown_list(want(self, "self").returns) end
function callable:generics() return show_all(want(self, "self").generics) end
function callable:setparameters(head, tail) edit(self).args = want_list(head, tail) end
function callable:setreturns(head, tail) edit(self).returns = want_list(head, tail) end
function callable:setgenerics(generics) edit(self).generics = want_all(generics, "the generics") end

function Type.__index(self, key)
    local n = load(node_of[self])
    if key == "tag" then return n.tag end
    local methods = of_tag[n.tag]
    local method = any[key] or methods and methods[key]
    if not method then error("a type of the kind '" .. n.tag .. "' has no '" .. tostring(key) .. "'", 2) end
    return method
end

function Type.__newindex() error("a type can only be changed through its methods", 2) end
function Type.__eq(a, b) return same(node_of[a], node_of[b], {}) end
function Type.__tostring(self) return host.show(finish(load(node_of[self]))) end
Type.__metatable = "The metatable is locked"

-- What the checker calls

local shared = {
    types = types,
    type = function(value) return if node_of[value] then "userdata" else type(value) end,
    typeof = function(value) return if node_of[value] then "type" else typeof(value) end,
}
for _, name in {
    "assert", "error", "getmetatable", "ipairs", "next", "pairs", "pcall", "print", "rawequal", "rawget", "rawlen", "rawset", "select",
    "setmetatable", "tonumber", "tostring", "unpack", "xpcall", "bit32", "buffer", "math", "string", "table", "utf8", "vector",
} do
    shared[name] = library[name]
end

-- For the globals of the type functions in one scope: the type functions and aliases that it sees, and what every one can use.
local Globals = {
    __index = function(globals, name)
        local value
        local kind, what = nil, nil
        if type(name) == "string" then kind, what = host.find(globals, name) end
        if kind == "function" then
            value = what()
        elseif kind == "type" then
            value = show(node(what, lasting))
        elseif kind == "alias" then
            value = function(...)
                local args = {}
                for i = 1, select("#", ...) do args[i] = finish(want((select(i, ...)), "argument #" .. i)) end
                return show(node(host.apply(what, args), family))
            end
        else
            value = shared[name]
            if value == nil then error("unknown global '" .. tostring(name) .. "'", 2) end
        end
        rawset(globals, name, value)
        return value
    end,
    -- One run must not see what another left.
    __newindex = function(_, name) error("a type function can't set the global '" .. tostring(name) .. "'", 2) end,
}

local function run(chunk, ...)
    family, changed = {}, false
    table.clear(texts)
    local args = {}
    for i = 1, select("#", ...) do args[i] = show(node((select(i, ...)), family)) end
    local result = chunk()(unpack(args))
    local n = node_of[result]
    if not n then error("the type function returned " .. typeof(result) .. ", not a type", 0) end
    return finish(n)
end

return Globals, run
