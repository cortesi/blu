--!strict
local Test = require("HiddenThing")
export type Foo = { [any]: Test.TestType }
return Test