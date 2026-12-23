--!strict
local Test = require("ExportedThing")
export type Foo = { [any]: Test.TestType }
return Test