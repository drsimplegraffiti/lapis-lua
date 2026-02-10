-- local Model = require("lapis.db.model").Model
--
-- local Players = Model:extend("players", {
--   timestamp = true, -- Automatically manages created_at and updated_at
--   get_rank = function(self)
--     if self.score > 1000 then return "Pro" end
--     return "Rookie"
--   end
-- })
--
-- return Players
--
--

local Model = require("lapis.db.model").Model

local Players = Model:extend("players", {
  timestamp = true,

  -- Add this helper method here!
  for_json = function(self)
    local res = {}
    for k, v in pairs(self) do
      -- Only keep data fields (strings, numbers, etc), skip methods
      if type(v) ~= "function" and k ~= "metatable" then
        res[k] = v
      end
    end
    -- You can also include virtual fields like rank
    res.rank = self:get_rank() 
    return res
  end,

  get_rank = function(self)
    if (self.score or 0) > 1000 then return "Pro" end
    return "Rookie"
  end
})

return Players
