
return function(...)
  local guards = { ... }

  return function(self)
    for _, guard in ipairs(guards) do
      local res = guard(self)
      if res then return res end
    end
  end
end
