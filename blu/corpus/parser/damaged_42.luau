
-- check for 'table modified during sorting'
local ok = pcall(table.sort, a, function (x, y)
          loadstring("a[7] = ''")() -- hide the modification from the lexical scope
          collectgarbage()
          return x<y
        end)
assert(not ok)

tt = {__lt = function (a,b) do a.val < b.val end}
a = {}
for i=1,10 do  a[i] = {val=math.random(100)}; setmetatable(a[i], tt); end
table.sort(a)
check(a, tt.__lt)
check(a)

-- force quicksort to degrade to heap sort
do
  -- discover quick sort killer (this triggers heap sort which is what we want more or less; note that the "internal" heap sort iterations will result in a different order that wouldn't fully defeat a vanilla quicksort)
  -- see https://igoro.com/archive/quicksort-killer/
  local keys = {}
  local candidate = 0
  local next = 0

  local t = table.create(100, 0)
  for k in t do
    t[k] = k
  end
