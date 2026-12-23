--!strict
local count = 1
while count do
    if count == 1 then break end
end
-- The loop ends though `count` is never false.
print(count.x)
