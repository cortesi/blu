local function f(n)
    while n > 0 do n -= 1 end
    while true do
        n += 1
        if n == 5 then continue end
        if n > 10 then break end
    end
    repeat
        local done = n < 0
        n -= 1
    until done
    repeat n += 1 until n == 7 or n == 9
    repeat break until true
    repeat print(n) until false
end
