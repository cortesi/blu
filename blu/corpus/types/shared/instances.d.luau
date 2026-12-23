declare class Vector3
    X: number
    Y: number
    Z: number
end

declare class Instance
    Name: string
    IsA: (Instance, string) -> boolean
end

declare class ExternScriptConnection extends Instance
    Disconnect: (ExternScriptConnection) -> ()
end

declare class Folder extends Instance
end

declare class Part extends Instance
    Position: Vector3
end

declare class WeldConstraint extends Instance
    Part0: Part?
    Part1: Part?
end
