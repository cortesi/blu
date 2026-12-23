print("Hello, 世界")
local x = 0
canvas.animate(function(time, delta)
    x += 1
    canvas.clear("#000000")
    canvas.circle(x, time, 10, "#ffffff")
end)
return 6 * 7
