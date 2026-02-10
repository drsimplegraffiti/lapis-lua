
local cjson = require("cjson.safe")

return function(self)
  if self.req.method ~= "POST" and self.req.method ~= "PUT" then
    return
  end

  ngx.req.read_body()
  local raw = ngx.req.get_body_data()

  if not raw then
    return {
      status = 400,
      json = { error = "Missing request body" }
    }
  end

  local body, err = cjson.decode(raw)
  if not body then
    return {
      status = 400,
      json = { error = "Invalid JSON body" }
    }
  end

  -- attach parsed body to request
  self.body = body
end
