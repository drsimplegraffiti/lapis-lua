local Players = require("models.player")
local Response = require("utils.response")
local Request = require("utils.request") -- Load the helper
local cache = ngx.shared.my_cache -- Access the dict we defined in nginx.conf

local PlayerController = {}



function PlayerController.create(self)
	local body, err = Request.get_json(self)

	if not body then
		return Response.json(400, { error = err })
	end

	if not body.name or body.name == "" then
		return Response.json(400, { error = "Name is required" })
	end

	-- 409 CONFLICT CHECK
	-- Check if a player with this name already exists
	local existing = Players:find({ name = body.name })
	if existing then
		return Response.json(409, {
			error = "Conflict",
			message = "A player with the name '" .. body.name .. "' already exists.",
		})
	end

	-- Create using Model
	local player = Players:create({
		name = body.name,
		score = body.score or 0,
		user_id = self.user and self.user.sub,
	})

	return Response.json(201, player)
end

function PlayerController.index(self)
	local all_players = Players:select("order by score desc")
	return Response.json(200, all_players)
end

function PlayerController.playersWithAboveZeroScores(self)
  local players = Players:select("where score > ? limit 2", 1);

	return Response.json(200, players)
end

function PlayerController.show(self)
	local player = Players:find(self.params.id)

	if not player then
		return Response.json(404, { error = "Player not found" })
	end

	-- Convert model instance to a plain table
	-- Lapis models store their data in the object itself
	local res = {}
	for k, v in pairs(player) do
		-- Only copy actual data, ignore functions/metatable stuff
		if type(v) ~= "function" and k ~= "metatable" then
			res[k] = v
		end
	end

	-- Add your custom rank logic
	res.rank = player:get_rank()

	return Response.json(200, res)
end

return PlayerController
