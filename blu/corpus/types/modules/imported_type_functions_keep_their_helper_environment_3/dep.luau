--!strict

type Private<T> = T
type function Identity(t) return Private(t) end
export type function Wrap(t) return Identity(t) end

return {}