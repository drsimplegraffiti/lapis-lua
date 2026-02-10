return function(self)
  local id = tonumber(self.params.id)
  if not id then
    return {
      status = 400,
      json = { error = "Invalid id parameter" }
    }
  end

  self.params.id = id
end

