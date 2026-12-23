local n = 0
canvas.animate(function(time, delta)
    n += 1
    print(n, time, delta)
end)
