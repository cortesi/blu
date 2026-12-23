
local b = buffer.create(100)
buffer.writef64(b, 0, 5)
buffer.readi8(b, 0)
