local jwt = require("resty.jwt")
local Response = require("utils.response")
local SECRET = os.getenv("JWT_SECRET") or "super-secret"

local Auth = {}

-- The raw logic
function Auth.protect(self)
    local header = self.req.headers["authorization"]
    if not header then
        return Response.json(401, { error = "Authorization header missing" })
    end

    local token = header:match("Bearer%s+(.+)")
    if not token then
        return Response.json(401, { error = "Invalid authorization format" })
    end

    local jwt_obj = jwt:verify(SECRET, token)
    if not jwt_obj.verified then
        return Response.json(401, { error = "Invalid or expired token" })
    end

    self.user = jwt_obj.payload
    return nil
end

-- The Wrapper: Use this in your routes
function Auth.protected(callback)
    return function(self)
        local err = Auth.protect(self)
        if err then
            return err
        end
        return callback(self)
    end
end

return Auth


-- local jwt = require("resty.jwt")
-- local Response = require("utils.response")
-- local SECRET = os.getenv("JWT_SECRET") or "super-secret"
--
-- local Auth = {}
--
-- function Auth.protect(self)
--     local header = self.req.headers["authorization"]
--     if not header then
--         return Response.json(401, { error = "Authorization header missing" })
--     end
--
--     local token = header:match("Bearer%s+(.+)")
--     if not token then
--         return Response.json(401, { error = "Invalid authorization format" })
--     end
--
--     local jwt_obj = jwt:verify(SECRET, token)
--     if not jwt_obj.verified then
--         return Response.json(401, { error = "Invalid or expired token" })
--     end
--
--     self.user = jwt_obj.payload
--     return nil
-- end
--
-- return Auth
