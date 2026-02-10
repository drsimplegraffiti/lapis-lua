local cjson = require("cjson")
local UserService = require("services.user_service")
local Response = require("utils.response")

local UserController = {}

function UserController.delete(self)
	local id = tonumber(self.params.id)
	if not id then
		return Response.json(400, { error = "Invalid user id" })
	end

	local ok, result = pcall(UserService.delete_user, id)
	if not ok then
		return Response.json(500, { error = tostring(result) })
	end

	if not result then
		return Response.json(404, { error = "User not found" })
	end

	return Response.json(204)
end

function UserController.index(self)
	local ok, users = pcall(UserService.list_users)
	if not ok then
		ngx.log(ngx.ERR, "Error fetching users: ", tostring(users))
		return Response.json(500, { error = "Internal Server Error" })
	end

	for _, u in ipairs(users) do
		u.password = nil
	end

	return Response.json(200, users)
end

function UserController.show(self)
	local id = tonumber(self.params.id)
	if not id then
		return Response.json(400, { error = "Invalid user ID" })
	end

	local ok, user_or_err = pcall(UserService.find_user_by_id, id)
	if not ok then
		ngx.log(ngx.ERR, "Error fetching user: ", debug.traceback(tostring(user_or_err)))

		return Response.json(500, { error = tostring(user_or_err) })
	end

	if not user_or_err then
		return Response.json(404, { error = "User not found" })
	end

	user_or_err.password = nil
	return Response.json(200, user_or_err)
end

function UserController.create(self)
	ngx.req.read_body()
	local body_data = ngx.req.get_body_data()
	if not body_data then
		return Response.json(400, { error = "Missing request body" })
	end

	local ok, body = pcall(cjson.decode, body_data)
	if not ok or type(body) ~= "table" then
		return Response.json(400, { error = "Invalid JSON body" })
	end

	if not body.name or not body.email or not body.password then
		return Response.json(400, { error = "name, email, and password are required" })
	end

	local user_ok, user =
		pcall(UserService.create_user, tostring(body.name), tostring(body.email), tostring(body.password))

	if not user_ok then
		local err_msg = tostring(user)

		if err_msg:match("duplicate key value violates unique constraint.*users_email_key") then
			return Response.json(409, { error = "Email already exists" })
		end

		ngx.log(ngx.ERR, "Error creating user: ", debug.traceback(err_msg))
		return Response.json(500, { error = "Internal Server Error" })
	end

	user.password = nil
	return Response.json(201, user)
end

function UserController.update(self)
	local id = tonumber(self.params.id)
	if not id then
		return Response.json(400, { error = "Invalid user id" })
	end

	ngx.req.read_body()
	local body_data = ngx.req.get_body_data()
	if not body_data then
		return Response.json(400, { error = "Missing request body" })
	end

	local ok, data = pcall(cjson.decode, body_data)
	if not ok or type(data) ~= "table" then
		return Response.json(400, { error = "Invalid JSON body" })
	end

	if not data.name and not data.email then
		return Response.json(400, { error = "At least one of name or email is required" })
	end

	local user_ok, user = pcall(
		UserService.update_user,
		id,
		data.name and tostring(data.name) or nil,
		data.email and tostring(data.email) or nil
	)

	if not user_ok then
		local err_msg = tostring(user)

		if err_msg:match("duplicate key value violates unique constraint.*users_email_key") then
			return Response.json(409, { error = "Email already exists" })
		end

		ngx.log(ngx.ERR, "Error updating user: ", debug.traceback(err_msg))
		return Response.json(500, { error = "Internal Server Error" })
	end

	if not user then
		return Response.json(404, { error = "User not found" })
	end

	return Response.json(200, user)
end

function UserController.profile(self)
    -- self.user is guaranteed to exist because of the 'protect' wrapper
    local user_id = self.user.sub

    local ok, fetched_user = pcall(UserService.find_user_by_id, user_id)
    if not ok then
        ngx.log(ngx.ERR, "Error fetching profile: ", debug.traceback(tostring(fetched_user)))
        return Response.json(500, { error = "Internal Server Error" })
    end

    if not fetched_user then
        return Response.json(404, { error = "User not found" })
    end

    fetched_user.password = nil
    return Response.json(200, fetched_user)
end


-- function UserController.profile(self)
-- 	-- self.user was set by authMiddleware.protect
-- 	local user_id = self.user.sub
--
-- 	local ok, fetched_user = pcall(UserService.find_user_by_id, user_id)
-- 	if not ok then
-- 		ngx.log(ngx.ERR, "Error: ", tostring(fetched_user))
-- 		return Response.json(500, { error = "Internal Server Error" })
-- 	end
--
-- 	if not fetched_user then
-- 		return Response.json(404, { error = "User not found" })
-- 	end
--
-- 	fetched_user.password = nil
-- 	return Response.json(200, fetched_user)
-- end

function UserController.user_paginate(self)
	local page = tonumber(self.params.page) or 1
	local limit = tonumber(self.params.limit) or 10

	local users, total = UserService.list_users_paginate({
		page = page,
		limit = limit,
		sort = self.params.sort,
		order = self.params.order,
		name = self.params.name,
		email = self.params.email,
	})

	local total_pages = math.ceil(total / limit)

	return Response.json(200, {
		data = users,
		meta = {
			page = page,
			limit = limit,
			total = total,
			total_pages = total_pages,
			sort = self.params.sort or "id",
			order = self.params.order or "asc",
			filters = {
				name = self.params.name,
				email = self.params.email,
			},
		},
	})
end

return UserController
