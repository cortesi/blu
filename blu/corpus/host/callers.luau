-- The host learns which chunk called it, however it was called.
print(who())
print(pcall(who))
print(coroutine.wrap(who)())
print(coroutine.wrap(function() return pcall(who) end)())
print(loadstring("return who()", "=other")())
