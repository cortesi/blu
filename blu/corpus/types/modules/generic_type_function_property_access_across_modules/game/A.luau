
        --!strict
        export type SerdesNode<T> = {
            _T: T,
        }

        type function GetTypeFromTypeNode(Node: type)
            return Node:readproperty(types.singleton("_T"))
        end

        export type Lib = {
            read Serialize: <T>(Node: T, Data: GetTypeFromTypeNode<T>) -> buffer,
            read Deserialize: <T>(Node: SerdesNode<T>, Buffer: buffer) -> T,

            read Test: SerdesNode<boolean>
        }

        const Lib: Lib = nil :: any

        const Type = Lib.Test

        const Result = Lib.Serialize(Type, true)
        const Data = Lib.Deserialize(Type, Result)

        return Lib
    