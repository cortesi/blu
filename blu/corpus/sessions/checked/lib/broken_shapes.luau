export type Shape = {name: string, sides: number}
local shapes = {}
function shapes.new(name: string, sides: number): Shape return {name = name, sides = "many"} end
return shapes
