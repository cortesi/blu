local via_pairs = require("./via_pairs")
local via_pass = require("./via_pass")
local via_dyn_index = require("./via_dyn_index")
local via_dynamic_key = require("./via_dynamic_key")
local via_class = require("./via_class")
local via_call_ret = require("./via_call_ret")

local function consume(x)
    return x
end

local function run(k: string)
    for _, v in pairs(via_pairs) do
        consume(v)
    end
    consume(via_pass)
    local _a = via_dyn_index[k]
    local _b = via_dynamic_key.static_one
    local obj = via_class.new()
    local _c = via_call_ret.fn_a
    return obj
end

return { run = run }
