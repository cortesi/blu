export type First = string -- First only.
export type Second = number
export type Third = string --[[ First only. ]]
export type Fourth = number
export type Object = {
first: string, -- First only.
second: number,
}
export type Fifth = string -- Fifth only.
-- Sixth docs.
-- More detail.
export type Sixth = number
--[[ One. ]] --[[ Two. ]]
export type Value = string
--[[ One. ]]--[[ Two. ]]export type Other = string
--[==[ A block
over lines. ]==]
--
export type Blocky = string
