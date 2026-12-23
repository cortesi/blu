--!strict
type d<d> = d
local x: d<number> = 1
local y: d<string> = 2
type Maybe<Maybe> = Maybe | nil
local z: Maybe<number> = "a"
type Same = Other<number>
type Other<Same> = Same
local s: Same = 1
