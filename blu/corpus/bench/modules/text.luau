--!strict
local text = {}
function text.trim(s: string): string return (s:gsub('^%s+', '')) end
function text.split(s: string, by: string): { string }
    local out = {}
    for part in s:gmatch('[^' .. by .. ']+') do table.insert(out, part) end
    return out
end
return text
