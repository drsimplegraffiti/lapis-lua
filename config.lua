-- local config = require("lapis.config")
--
-- config("development", {
--   port = 8086,
--   postgres = {
--     host = "127.0.0.1",
--     user = "lapis_user",
--     password = "lapis_pass",
--     database = "lapis_app",
--     port = 5432
--   },
--   logging = { queries = true, requests = true }
-- })
--
--

-- local config = require("lapis.config")
--
-- config("development", {
--   port = 8086,
--   postgres = {
--     host = "127.0.0.1",
--     user = "lapis_user",
--     password = "lapis_pass",
--     database = "lapis_app",
--     port = 5432
--   },
--   -- This enables the detailed console output for Lapis-specific events
--   logging = {
--     queries = true,
--     requests = true
--   }
-- })
--
--
--

local config = require("lapis.config")

local env = {}
local f = io.open(".env", "r")
if f then
  for line in f:lines() do
    local k, v = line:match("^%s*([^#%s=]+)%s*=%s*(.-)%s*$")
    if k and v then
      v = v:gsub("^['\"]", ""):gsub("['\"]$", "")
      env[k] = v
    end
  end
  f:close()
end

config("development", {
  port = tonumber(env.PORT) or 8086,
  postgres = {
    host     = env.DB_HOST or "127.0.0.1",
    user     = env.DB_USER or "lapis_user",
    password = env.DB_PASS or "lapis_pass",
    database = env.DB_NAME or "lapis_app",
    port     = tonumber(env.DB_PORT) or 5432
  },
  jwt_secret = env.JWT_SECRET or "default-secret-key",
  logging = {
    queries = true,
    requests = true
  }
})
