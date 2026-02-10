
local logger = {}

function logger.log(self)
  local log_msg = string.format("[%s] %s %s", ngx.var.time_local, self.req.method, self.req.path)
  local file = io.open("logs/app.log", "a+")
  file:write(log_msg.."\n")
  file:close()
end

return logger




-- local logger = {}
--
-- function logger.log(request)
--   ngx.log(ngx.INFO, "[", request.req.method, "] ", request.req.path)
-- end
--
-- return logger
