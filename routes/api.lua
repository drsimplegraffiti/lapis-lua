return function(app)
	local user = require("controllers.user")
	local auth = require("controllers.auth")
	local health= require("controllers.health")
	local player = require("controllers.player")
	local protect = require("middlewares.auth").protected
  local UploadController = require("controllers.upload")

  app:get("/", health.index)

app:post("/players/avatar", protect(function(self)
    return UploadController.upload_avatar(self)
end))

	app:post("/login", auth.login)
	app:get("/profile", protect(user.profile))

	app:get("/users", user.index)
	app:get("/users/page", user.user_paginate)
	app:post("/users", user.create)
	app:get("/users/:id", user.show)
	app:delete("/users/:id", user.delete)
	app:put("/users/:id", user.update)

	app:get("/players", player.index)


	app:post("/players", protect(player.create)) -- Protected: must be logged in to create


	app:get("/players/:id", player.show)

	app:match("/*", auth.not_found)
end
