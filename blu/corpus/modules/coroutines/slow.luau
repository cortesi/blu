print("slow starts")
local got = coroutine.yield("early")
print("slow goes on with", got)
return "late"
