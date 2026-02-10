```text
myapp/
├── app.lua                # main entry
├── config.lua             # environment config
├── nginx.conf             # optional custom nginx config
├── routes/
│   └── api.lua
├── controllers/
│   ├── auth.lua
│   └── health.lua
├── models/
│   └── user.lua
├── services/
│   └── user_service.lua
├── db/
│   ├── connection.lua
    |--- init.lua
    |--- schema.sql
│   └── migrations/
├── middlewares/
│   └── logger.lua
├── utils/
│   └── response.lua
└── logs/
    └── app.log
```


```bash
curl -fsSL https://openresty.org/package/pubkey.gpg \
  | sudo gpg --dearmor -o /usr/share/keyrings/openresty.gpg
```


```bash
echo "deb [signed-by=/usr/share/keyrings/openresty.gpg] \
http://openresty.org/package/ubuntu noble main" \
| sudo tee /etc/apt/sources.list.d/openresty.list

```


```bash
sudo apt update
sudo apt install openresty
```

```bash
openresty -v

nginx version: openresty/1.27.1.2
```


```bash

mkdir -p routes controllers models services db/migrations middlewares utils logs

touch app.lua config.lua nginx.conf \
      routes/api.lua \
      controllers/health.lua controllers/auth.lua \
      models/user.lua \
      services/user_service.lua \
      db/schema.moon \
      middlewares/logger.lua \
      utils/response.lua \
      logs/app.log
```


### Run the app
```bash
LAPIS_ENV=development lapis server
```

### check if the app is running
```bash
lsof -i :8080
#or
curl http://localhost:8080/health
```


#### CRUD
```bash

sudo apt install lua5.1 luarocks postgresql postgresql-contrib
sudo luarocks install lapis
sudo luarocks install lapis-orm
```


### connect to db
```sql
sudo -u postgres psql
CREATE DATABASE lapis_app;
CREATE USER lapis_user WITH PASSWORD 'lapis_pass';
GRANT ALL PRIVILEGES ON DATABASE lapis_app TO lapis_user;
```


#### migrate
```bash
lapis migrate
```


###  Test

```bash
# create user
curl -X POST http://localhost:8086/users \
  -d "name=John&email=john@example.com&password=123"

# list users
curl http://localhost:8085/users

# get user
curl http://localhost:8085/users/1

# update user
curl -X PUT http://localhost:8085/users/1 -d "name=John Doe"

# delete user
curl -X DELETE http://localhost:8085/users/1
```


### db
```bash
sudo -u postgres psql
psql -U postgres -h 127.0.0.1
CREATE USER lapis_user WITH PASSWORD 'lapis_pass';
CREATE DATABASE lapis_app OWNER lapis_user;
GRANT ALL PRIVILEGES ON DATABASE lapis_app TO lapis_user;
\q


psql -h 127.0.0.1 -U lapis_user -d lapis_app


CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL
);



INSERT INTO users (name, email, password)
VALUES ('Alice', 'alice@example.com', '1234');

```



#### restart server
```bash
# kill any old process and restart in one line
sudo lsof -ti:8086 | xargs sudo kill -9
lapis server development
```



```bash

curl -X POST http://localhost:8086/users \
  -H "Content-Type: application/json" \
  --data-raw '{
    "name": "mimi",
    "email": "mimi@test.com",
    "password": "1234"
  }'


```



#### hash password
```bash
luarocks install lua-resty-bcrypt
```



```bash
curl -X DELETE http://localhost:8086/users/1

curl -X PUT http://localhost:8086/users/2 \
  -H "Content-Type: application/json" \
  -d '{"name":"Alice Updated","email":"alice2@test.com"}'



```



```bash

curl "http://localhost:8086/users?page=1&limit=10&sort=email&order=asc&name=alice"


curl "http://localhost:8086/users/page?page=1&limit=2&sort=email&order=asc&name=alice"



 curl "http://localhost:8086/users/page?page=1&limit=2&sort=email&order=asc" | jq .                                     
```


```sql

CREATE TABLE user_files (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    filename TEXT NOT NULL,
    filepath TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
```


```bash
curl -X POST http://localhost:8086/users/1/files \
  -F "file=@/home/username/Pictures/profile.jpg"


curl -X POST http://localhost:8086/users/1/files \
  -F "file=@/home/username/Pictures/profile.jpg" \
  -F "description=My profile picture"
```


```bash
sudo luarocks install luafilesystem
sudo luarocks install lua-resty-jwt
sudo luarocks install lua-resty-bcrypt


sudo openresty -s reload
# or
sudo nginx -s reload
```


```bash
curl -H "Authorization: Bearer <y" \
     http://localhost:8086/profile
```



```lua

return function(app)
	local user = require("controllers.user")
	local auth = require("controllers.auth")
	local protect = require("middlewares.auth").protected

	app:post("/login", auth.login)
	app:get("/profile", protect(user.profile))

	-- app:get("/profile", function(self)
	-- 	local err = authMiddleware.protect(self)
	-- 	if err then
	-- 		return err
	-- 	end -- Stops execution and returns 401 if auth fails
	--
	-- 	return user.profile(self)
	-- end)

	app:get("/users", user.index)
	app:get("/users/page", user.user_paginate)
	app:post("/users", user.create)
	app:get("/users/:id", user.show)
	app:delete("/users/:id", user.delete)
	app:put("/users/:id", user.update)

	-- app:match("/*", function(self)
	-- 	return {
	-- 		status = 404,
	-- 		json = {
	-- 			error = "API endpoint not found",
	-- 			path = self.req.parsed_url.path,
	-- 			method = self.req.method,
	-- 		},
	-- 	}
	-- end)
	--
	-- CATCH-ALL 404
	app:match("/*", auth.not_found)
end
```



#### get mimie types:
```bash
 cp /etc/nginx/mime.types .   
```


#### dotenv
```bash
luarocks install lua-dotenv
```


```sql
CREATE TABLE players (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  score INTEGER DEFAULT 0,
  level INTEGER DEFAULT 1,
  user_id INTEGER REFERENCES users(id), -- Optional: link to your existing users
  created_at TIMESTAMP NOT NULL,
  updated_at TIMESTAMP NOT NULL
);
```


```bash
sudo luarocks install tableshape

sudo luarocks install magick

sudo luarocks install web_sanitize

sudo luarocks install lapis-exceptions
```

```bash
mkdir -p static/uploads
chmod 775 static/uploads
```
