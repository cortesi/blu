--!strict

export type function Identity(t) return t end
export type function Wrap(t) return Identity(t) end

return {}