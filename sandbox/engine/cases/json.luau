local codec = require("json")
local doc = codec.deserialize([[{"a":[],"b":[null,"text",2],"obj":{}}]])
assert(codec == json)
assert(json.get_string(doc, {"b", 2}) == "text")
assert(json.get_boolean(doc, {"b", 2}) == nil)
assert(json.get_number(doc, {"b", 3}) == 2)
assert(json.get_array(doc, {"a"}) ~= nil and json.get_array(doc, {"obj"}) == nil)
assert(json.get(doc, {"b", 1}) == json.null)
local cycle = {}
cycle.next = cycle
assert(not pcall(json.serialize, cycle))
assert(not pcall(json.deserialize, "["))
print(json.serialize(doc))
print(json.serialize(json.ordered({{"z", 1}, {"a", 2}})))
return true
