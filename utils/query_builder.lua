
local db = require("lapis.db")

local QueryBuilder = {}

local function safe_sort(sort, allowed, default)
  if allowed[sort] then
    return sort
  end
  return default
end

function QueryBuilder.build(opts)
  local where = {}
  local values = {}

  -- filters
  if opts.filters then
    for field, value in pairs(opts.filters) do
      if value and value ~= "" then
        table.insert(where, field .. " ILIKE ?")
        table.insert(values, "%" .. value .. "%")
      end
    end
  end

  local where_sql = ""
  if #where > 0 then
    where_sql = "WHERE " .. table.concat(where, " AND ")
  end

  -- sorting
  local sort = safe_sort(opts.sort, opts.allowed_sorts, opts.default_sort)
  local order = (opts.order == "desc") and "DESC" or "ASC"

  -- pagination
  local limit = tonumber(opts.limit) or 10
  local page  = tonumber(opts.page) or 1
  local offset = (page - 1) * limit

  table.insert(values, limit)
  table.insert(values, offset)

  return {
    where_sql = where_sql,
    order_sql = string.format("ORDER BY %s %s", sort, order),
    limit_sql = "LIMIT ? OFFSET ?",
    values = values
  }
end

return QueryBuilder
