
local http = require("resty.http")
local cjson = require("cjson")

local function get_profile(token)
    local client = http.new()

    local res, err = client:request_uri("http://localhost:8086/profile", {
        method = "GET",
        headers = {
            ["Authorization"] = "Bearer " .. token,
            ["Accept"] = "application/json"
        },
        ssl_verify = false
    })

    if not res then
        ngx.say("Request failed: ", err)
        return
    end

    ngx.say("Status: ", res.status)
    ngx.say("Body: ", res.body)

    local body_table = cjson.decode(res.body)
    return body_table
end

-- Example usage:
local token = "<your-jwt-token>"
local profile = get_profile(token)
