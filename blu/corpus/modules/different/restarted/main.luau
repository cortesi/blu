-- The host gives up during the first run, while a module loads, and then starts this again.
runs = (runs or 0) + 1
print("run", runs, require("endless"))
