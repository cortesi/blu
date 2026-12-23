tries += 1
if tries < 3 then error("try " .. tries) end
return "ready after " .. tries
