local cjson = require("cjson")

local Request = {}

function Request.get_json(self)
    ngx.req.read_body()
    local body_data = ngx.req.get_body_data()
    
    if not body_data then
        return nil, "Missing request body"
    end

    local ok, body = pcall(cjson.decode, body_data)
    if not ok or type(body) ~= "table" then
        return nil, "Invalid JSON body"
    end

    return body
end

return Request
