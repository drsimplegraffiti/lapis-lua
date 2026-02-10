
local db = require("db.connection")
local QueryBuilder = require("utils.query_builder")
local Hash = require("utils.hash")

local UserService = {}

function UserService.delete_user(id)
  local res = db.query(
    "DELETE FROM users WHERE id = ? RETURNING id",
    id
  )
  return res[1]
end


function UserService.verify_login(email, password)
  local user = db.query("SELECT * FROM users WHERE email = ? LIMIT 1", email)[1]
  if user and Hash.verify_password(password, user.password) then
    return user
  end
  return nil, "Invalid email or password"
end

function UserService.create_user(name, email, password)
  local hashed = Hash.hash_password(password)
  local res = db.query([[
    INSERT INTO users (name, email, password)
    VALUES (?, ?, ?)
    RETURNING *
  ]], name, email, hashed) -- Note: No curly braces around name, email, password

  return res[1]
end


function UserService.list_users()
  return db.query("SELECT * FROM users")
end


function UserService.find_user_by_id(id)
  return db.query(
  "SELECT * FROM users WHERE id = ?",
  id
)
end



function UserService.find_user(opts)
  if opts.id then
    local res = db.query(
      "SELECT * FROM users WHERE id = ? LIMIT 1",
      opts.id
    )
    return res[1]

  elseif opts.email then
    local res = db.query(
      "SELECT * FROM users WHERE email = ? LIMIT 1",
      opts.email
    )
    return res[1]

  else
    return nil, "id or email required"
  end
end

-- function UserService.find_user(opts)
--     if opts.id then
--         return db.query("SELECT * FROM users WHERE id = ? LIMIT 1", { opts.id })[1]
--     elseif opts.email then
--         return db.query("SELECT * FROM users WHERE email = ? LIMIT 1", { opts.email })[1]
--     else
--         return nil, "id or email required"
--     end
-- end


function UserService.update_user(id, name, email)
  local res = db.query([[
    UPDATE users
    SET name = ?, email = ?
    WHERE id = ?
    RETURNING id, name, email
  ]],  name, email, id )

  return res[1]
end




-- LIST WITH PAGING / SORT / FILTER


function UserService.list_users_paginate(params)
  local qb = QueryBuilder.build({
    filters = {
      name  = params.name,
      email = params.email
    },
    sort = params.sort,
    order = params.order,
    page = params.page,
    limit = params.limit,
    allowed_sorts = {
      id = true,
      name = true,
      email = true,
      created_at = true
    },
    default_sort = "id"
  })

  -- 1️⃣ Get total count for meta
  local count_sql = string.format([[
    SELECT COUNT(*) AS total
    FROM users
    %s
  ]], qb.where_sql)

  local total = db.query(count_sql, unpack(qb.values, 1, #qb.values - 2))[1].total -- exclude limit/offset

  -- 2️⃣ Get paginated rows
  local sql = string.format([[
    SELECT id, name, email
    FROM users
    %s
    %s
    %s
  ]],
    qb.where_sql,
    qb.order_sql,
    qb.limit_sql
  )

  local rows = db.query(sql, unpack(qb.values))

  return rows, tonumber(total)
end



return UserService
