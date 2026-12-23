declare extern type RBXScriptConnection with
    Disconnect: (RBXScriptConnection) -> ()
end

declare extern type RBXScriptSignal with
    Connect: (RBXScriptSignal, (...any) -> ()) -> RBXScriptConnection
    connect: (RBXScriptSignal, (...any) -> ()) -> RBXScriptConnection
end

declare extern type Instance with
    Name: string
    CFrame: any
    Clone: (Instance) -> Instance
    read Parent: Instance
    write Parent: Instance
    [string]: any
end

declare extern type Part extends Instance with
    BrickColor: string
    write Parent: Instance
end

declare extern type Workspace extends Instance with
    read ChildAdded: RBXScriptSignal
    read Coins: Instance
    read Part: Part
end

declare extern type Script extends Instance with
    read Coin: Instance
    read Parent: Workspace
    write Parent: Instance
end

declare game: any
declare workspace: Workspace
declare script: Script
