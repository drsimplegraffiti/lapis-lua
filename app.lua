---@diagnostic disable: undefined-global
local lapis = require("lapis")
local app = lapis.Application()
-- This silences the global write warning for lpeg
_G.lpeg = require("lpeg")

require("routes.api")(app)

print("Server running on PORT 8086")


function app:handle_error(err, trace)
  print("\27[31m[ERROR]\27[0m", tostring(err))
  print("\27[33m[TRACE]\27[0m", trace)
  ngx.log(ngx.ERR, "UNHANDLED ERROR: ", tostring(err))
  ngx.log(ngx.ERR, trace)

  return {
    status = 500,
    json = { error = "Internal Server Error" }
  }
end

return app
