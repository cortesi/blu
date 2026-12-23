--!strict
type function Helper(t) return t end
export type function Wrap(t) return Helper(t) end
return {}