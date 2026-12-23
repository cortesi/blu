
        --!strict
        const Lib = require("game/A")

        const Type = Lib.Test

        const Result = Lib.Serialize(Type, true)
        const Data = Lib.Deserialize(Type, Result)
    