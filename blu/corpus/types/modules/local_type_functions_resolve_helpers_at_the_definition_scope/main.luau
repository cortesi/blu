--!strict
type function Helper(t) return t end
type function Wrap(t) return Helper(t) end
do
    type function Helper(t) return types.number end
    local value: Wrap<string> = "ok"
end
return {}
