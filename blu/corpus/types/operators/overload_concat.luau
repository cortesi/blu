
        type classData = {
            b:buffer;
            len:number;
        }
        local metatable = {
            __concat = function(self:cls,str:string):cls
                buffer.writestring(self.b,self.len,str)
                self.len+=#str
                return self
            end;
        }

        export type cls = typeof(setmetatable({}::classData, metatable))

        --returns a long string
        local new = function():cls
            return setmetatable({
                b = buffer.create(100_000::number);
                len = 0;
            }::classData,metatable)::cls
        end
        local class = new()

        class ..= "Hello"
    