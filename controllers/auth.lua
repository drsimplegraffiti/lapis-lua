local cjson = require("cjson")
local jwt = require("resty.jwt")
local UserService = require("services.user_service")
local Response = require("utils.response")

local SECRET = os.getenv("JWT_SECRET") or "super-secret"
local EXPIRES_IN = 60 * 60 * 24 -- 24 hours

local AuthController = {}

function AuthController.not_found(self)
    return {
        status = 404,
        json = {
            error = "API endpoint not found",
            path = self.req.parsed_url.path,
            method = self.req.method,
        },
    }
end

function AuthController.login(self)
	ngx.req.read_body()
	local body_data = ngx.req.get_body_data()
	if not body_data then
		return Response.json(400, { error = "Missing request body" })
	end

	local ok, body = pcall(cjson.decode, body_data)
	if not ok or type(body) ~= "table" then
		return Response.json(400, { error = "Invalid JSON body" })
	end

	if not body.email or not body.password then
		return Response.json(400, { error = "email and password are required" })
	end

	local user, err = UserService.verify_login(tostring(body.email), tostring(body.password))
	if not user then
		return Response.json(401, { error = "Invalid credentials" })
	end

	local now = ngx.time()
	local token = jwt:sign(SECRET, {
		header = { typ = "JWT", alg = "HS256" },
		payload = { sub = user.id, email = user.email, iat = now, exp = now + EXPIRES_IN },
	})

	user.password = nil

	return Response.json(200, {
		access_token = token,
		token_type = "Bearer",
		expires_in = EXPIRES_IN,
		user = user,
	})
end

return AuthController
