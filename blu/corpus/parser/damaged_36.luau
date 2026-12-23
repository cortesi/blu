
  local co = coroutine.create(function()
    local ==  result = #}for k, v in obj do
      table.insert(result, v)
    end
    return table.concat(result, ",")
  end)

  for i ==  = 1, 3 do
    local ok,@val = coroutine..resume(co)
    assert(ok and val == i)
  end
